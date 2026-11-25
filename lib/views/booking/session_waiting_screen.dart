import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/notification_service.dart';
import '../../services/timezone_service.dart';
import '../live_chat/reader_chat_screen.dart';
import '../main_navigation.dart';
import 'order_history_screen.dart';

class SessionWaitingScreen extends StatefulWidget {
  final BookingModel booking;

  const SessionWaitingScreen({super.key, required this.booking});

  @override
  State<SessionWaitingScreen> createState() => _SessionWaitingScreenState();
}

class _SessionWaitingScreenState extends State<SessionWaitingScreen> {
  @override
  void initState() {
    super.initState();
    _scheduleSessionNotification();
  }

  void _scheduleSessionNotification() {
    try {
      final dateParts = widget.booking.sessionDate.split('-');
      final timeParts = widget.booking.sessionTimeWib.split(':');
      final sessionDateTime = DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      NotificationService.instance.scheduleSessionReminder(
        id: widget.booking.id.hashCode,
        serviceTitle: widget.booking.serviceTitle,
        sessionTime: sessionDateTime,
        reminderMinutes: widget.booking.reminderMinutes,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final timeRangeWib = TimezoneService.instance.calculateTimeRangeWib(
      startWib: widget.booking.sessionTimeWib,
      durationMinutesPerSession: widget.booking.durationMinutes,
      sessionsCount: widget.booking.sessionsCount,
    );

    return Scaffold(
      backgroundColor: AppColors.voidBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.mysticButton,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.celestialCyan.withValues(alpha: 0.4),
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.check_circle_outline, color: Colors.white, size: 50),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                "SESI KAMU BERHASIL DIJADWALKAN!",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.arcaneSilver,
                      letterSpacing: 1.4,
                      fontSize: 18,
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Slot konsultasi malammu sudah terkunci. Reader akan menyapamu saat sesi tiba.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.shimmerSilver, fontSize: 13),
              ),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.4)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Status Pembayaran", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.successEmerald.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.successEmerald),
                          ),
                          child: const Text(
                            "BERHASIL (Confirmed)",
                            style: TextStyle(
                              color: AppColors.successEmerald,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white10, height: 24),
                    _buildInfoRow("Kode Pesanan", widget.booking.id),
                    _buildInfoRow("Layanan", widget.booking.serviceTitle),
                    _buildInfoRow("Tanggal", widget.booking.sessionDate),
                    _buildInfoRow("Jadwal Sesi", timeRangeWib),
                    _buildInfoRow("Durasi", "${widget.booking.sessionsCount} Sesi (${widget.booking.sessionsCount * widget.booking.durationMinutes} Menit)"),
                    _buildInfoRow("Total Pembayaran", formatIdr(widget.booking.totalPrice)),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.deepSpace,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.celestialCyan.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined, color: AppColors.celestialCyan, size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Pengingat Otomatis (${widget.booking.reminderMinutes} Menit)",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            "Notifikasi lokal akan dikirimkan ${widget.booking.reminderMinutes} menit sebelum jadwal konsultasi dimulai.",
                            style: TextStyle(
                              color: AppColors.shimmerSilver.withValues(alpha: 0.9),
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReaderChatScreen(initialBooking: widget.booking),
                    ),
                  );
                },
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text("Buka Ruang Obrolan Reader"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonPurple,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                  );
                },
                icon: const Icon(Icons.receipt_long_outlined, color: AppColors.celestialCyan),
                label: const Text("Lihat Riwayat Pesanan", style: TextStyle(color: AppColors.celestialCyan)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: BorderSide(color: AppColors.celestialCyan.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 10),

              TextButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.home_outlined, color: AppColors.shimmerSilver, size: 18),
                label: const Text("Kembali ke Beranda", style: TextStyle(color: AppColors.shimmerSilver)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
