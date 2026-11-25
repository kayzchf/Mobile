import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/db_helper.dart';
import '../../services/online_cloud_service.dart';
import '../../services/timezone_service.dart';
import 'session_waiting_screen.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;
  final int initialCountdownSeconds;

  const PaymentScreen({
    super.key,
    required this.booking,
    this.initialCountdownSeconds = 15 * 60,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late int _remainingSeconds;
  Timer? _timer;
  bool _isChecking = false;
  bool _isExpired = false;
  late BookingModel _currentBooking;

  @override
  void initState() {
    super.initState();
    _currentBooking = widget.booking;
    _remainingSeconds = widget.initialCountdownSeconds;
    _isExpired = _remainingSeconds <= 0;
    if (!_isExpired) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        if (mounted) {
          setState(() => _remainingSeconds--);
        }
      } else {
        timer.cancel();
        _handleTimeoutExpired();
      }
    });
  }

  Future<void> _handleTimeoutExpired() async {
    if (!mounted) return;
    setState(() => _isExpired = true);
    await DatabaseHelper.instance.updateBookingPaymentStatus(_currentBooking.id, 'EXPIRED');
  }

  void _regenerateInvoice() {
    final refreshedId = "ARC-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}";
    setState(() {
      _currentBooking = _currentBooking.copyWith(
        id: refreshedId,
        paymentStatus: 'PENDING_PAYMENT',
        qrisReference: "SANDBOX-QRIS-$refreshedId",
      );
      _remainingSeconds = widget.initialCountdownSeconds > 0 ? widget.initialCountdownSeconds : 15 * 60;
      _isExpired = false;
    });
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.mysticViolet,
        content: Text("Tagihan simulasi baru dibuat. Timer 15 menit dimulai ulang."),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return "${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  Future<void> _confirmSimulationPayment() async {
    if (_isExpired || _isChecking) return;
    setState(() => _isChecking = true);

    await Future.delayed(const Duration(milliseconds: 500));

    final confirmedBooking = _currentBooking.copyWith(paymentStatus: 'CONFIRMED');
    await DatabaseHelper.instance.insertBooking(confirmedBooking);
    OnlineCloudService.instance.syncBookingToCloud(confirmedBooking);

    if (!mounted) return;
    setState(() => _isChecking = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.successEmerald,
        content: Text("✨ Simulasi pembayaran terkonfirmasi! Jadwal sesi malammu sudah dikunci."),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SessionWaitingScreen(booking: confirmedBooking),
      ),
    );
  }

  /// Deterministic QR-like finder & data grid driven by the actual booking reference.
  List<bool> _buildMatrixPattern(String seed) {
    const size = 11;
    final hash = seed.codeUnits.fold<int>(17, (acc, c) => (acc * 31 + c) & 0x7fffffff);
    final cells = List<bool>.filled(size * size, false);

    void drawFinder(int top, int left) {
      for (int r = 0; r < 3; r++) {
        for (int c = 0; c < 3; c++) {
          final isBorder = r == 0 || r == 2 || c == 0 || c == 2;
          final isCenter = r == 1 && c == 1;
          cells[(top + r) * size + (left + c)] = isBorder || isCenter;
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, size - 3);
    drawFinder(size - 3, 0);

    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final inTopLeft = r < 4 && c < 4;
        final inTopRight = r < 4 && c >= size - 4;
        final inBottomLeft = r >= size - 4 && c < 4;
        if (inTopLeft || inTopRight || inBottomLeft) continue;
        final bit = ((hash >> ((r * size + c) % 24)) ^ (r * 7 + c * 13)) & 1;
        cells[r * size + c] = bit == 1;
      }
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final totalStr = formatIdr(_currentBooking.totalPrice);
    final timeRangeWib = TimezoneService.instance.calculateTimeRangeWib(
      startWib: _currentBooking.sessionTimeWib,
      durationMinutesPerSession: _currentBooking.durationMinutes,
      sessionsCount: _currentBooking.sessionsCount,
    );
    final matrix = _buildMatrixPattern(_currentBooking.id);

    return Scaffold(
      backgroundColor: AppColors.voidBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.brightLavender),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "CHECKOUT QRIS",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.arcaneSilver,
                letterSpacing: 1.5,
                fontSize: 17,
              ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timer / Expiry Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _isExpired
                      ? AppColors.errorCrimson.withValues(alpha: 0.16)
                      : AppColors.warningOrange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isExpired ? AppColors.errorCrimson : AppColors.warningOrange,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
                          color: _isExpired ? AppColors.errorCrimson : AppColors.warningOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isExpired ? "Status: EXPIRED" : "Batas Waktu Bayar",
                          style: TextStyle(
                            color: _isExpired ? AppColors.errorCrimson : AppColors.warningOrange,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _isExpired ? "00:00" : _formatTimer(_remainingSeconds),
                      style: TextStyle(
                        color: _isExpired ? AppColors.errorCrimson : AppColors.warningOrange,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sandbox QRIS Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.45)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.celestialCyan.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.celestialCyan.withValues(alpha: 0.5)),
                      ),
                      child: const Text(
                        "SIMULASI QRIS (SANDBOX DEMO)",
                        style: TextStyle(
                          color: AppColors.celestialCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "ARCANOVA TAROT",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Ref: ${_currentBooking.id}",
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                    const SizedBox(height: 16),

                    // Clean QR Code Payload Frame
                    Opacity(
                      opacity: _isExpired ? 0.35 : 1.0,
                      child: Container(
                        width: 196,
                        height: 196,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: matrix.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 11,
                            crossAxisSpacing: 1.5,
                            mainAxisSpacing: 1.5,
                          ),
                          itemBuilder: (_, idx) => Container(
                            decoration: BoxDecoration(
                              color: matrix[idx] ? const Color(0xFF090A15) : Colors.white,
                              borderRadius: BorderRadius.circular(1.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _currentBooking.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColors.mysticViolet,
                            content: Text("Kode transaksi simulasi disalin."),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 14, color: AppColors.shimmerSilver),
                      label: const Text(
                        "Salin Kode Transaksi",
                        style: TextStyle(color: AppColors.shimmerSilver, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Order Summary Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    _summaryRow("Paket Layanan", _currentBooking.serviceTitle),
                    _summaryRow("Tanggal Sesi", _currentBooking.sessionDate),
                    _summaryRow("Jadwal", timeRangeWib),
                    _summaryRow("Jumlah Sesi", "${_currentBooking.sessionsCount} Sesi"),
                    const Divider(color: Colors.white12, height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Tagihan (IDR)",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          totalStr,
                          style: const TextStyle(
                            color: AppColors.celestialCyan,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (_isExpired) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.errorCrimson.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.errorCrimson.withValues(alpha: 0.5)),
                  ),
                  child: const Text(
                    "Waktu pembayaran 15 menit telah habis. Silakan buat tagihan simulasi baru agar slot tetap aman.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.errorCrimson, fontSize: 12, height: 1.4),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _regenerateInvoice,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Buat Tagihan Ulang"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warningOrange,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ] else ...[
                ElevatedButton.icon(
                  onPressed: _isChecking ? null : _confirmSimulationPayment,
                  icon: _isChecking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.verified_outlined),
                  label: Text(
                    _isChecking ? "Memproses Simulasi..." : "Konfirmasi Simulasi Pembayaran",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonPurple,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                "Catatan: Ini adalah alur simulasi QRIS untuk purwarupa akademik dan belum terhubung ke payment gateway komersial.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 11, height: 1.3),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
