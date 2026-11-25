import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/auth_service.dart';
import '../../services/db_helper.dart';
import '../../services/timezone_service.dart';
import '../live_chat/reader_chat_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  final List<BookingModel>? initialBookingsForPreview;

  const OrderHistoryScreen({super.key, this.initialBookingsForPreview});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<BookingModel> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialBookingsForPreview != null) {
      _orders = widget.initialBookingsForPreview!;
      _isLoading = false;
    } else {
      _loadOrders();
    }
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    final user = AuthService.instance.currentUser;
    if (user != null && user.id != null) {
      final list = await DatabaseHelper.instance.getUserBookings(user.id!);
      if (mounted) {
        setState(() {
          _orders = list;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _orders = [];
          _isLoading = false;
        });
      }
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        return AppColors.successEmerald;
      case 'COMPLETED':
        return AppColors.celestialCyan;
      case 'EXPIRED':
      case 'CANCELLED':
        return AppColors.errorCrimson;
      default:
        return AppColors.warningOrange;
    }
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        return 'Terkonfirmasi';
      case 'COMPLETED':
        return 'Selesai';
      case 'EXPIRED':
        return 'Kedaluwarsa';
      case 'CANCELLED':
        return 'Dibatalkan';
      default:
        return 'Menunggu Bayar';
    }
  }

  @override
  Widget build(BuildContext context) {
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
          "RIWAYAT SESI KAMU",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.arcaneSilver,
                letterSpacing: 1.5,
                fontSize: 17,
              ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.neonPurple))
            : _orders.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) => _buildOrderCard(_orders[index]),
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.4)),
              ),
              child: const Icon(Icons.receipt_long_outlined, color: AppColors.brightLavender, size: 42),
            ),
            const SizedBox(height: 18),
            const Text(
              "Belum Ada Riwayat Pemesanan",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Semua pesanan konsultasi tarot yang sudah kamu jadwalkan akan tampil rapi di sini.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BookingModel item) {
    final badgeColor = _statusColor(item.paymentStatus);
    final badgeText = _statusLabel(item.paymentStatus);
    final timeRangeWib = TimezoneService.instance.calculateTimeRangeWib(
      startWib: item.sessionTimeWib,
      durationMinutesPerSession: item.durationMinutes,
      sessionsCount: item.sessionsCount,
    );
    final canOpenChat = item.paymentStatus == 'CONFIRMED' || item.paymentStatus == 'COMPLETED';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSurface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.confirmation_number_outlined, size: 15, color: AppColors.celestialCyan),
                  const SizedBox(width: 6),
                  Text(
                    item.id,
                    style: const TextStyle(
                      color: AppColors.shimmerSilver,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: badgeColor),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.serviceTitle,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.brightLavender),
              const SizedBox(width: 6),
              Text(
                "${item.sessionDate} • $timeRangeWib",
                style: const TextStyle(color: AppColors.shimmerSilver, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.schedule_outlined, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                "${item.sessionsCount} Sesi (${item.sessionsCount * item.durationMinutes} Menit) • Pengingat ${item.reminderMinutes} mnt",
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Total Pembayaran", style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  Text(
                    formatIdr(item.totalPrice),
                    style: const TextStyle(
                      color: AppColors.celestialCyan,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.successEmerald,
                      content: Text("Kode pesanan berhasil disalin."),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, size: 15, color: AppColors.arcaneSilver),
                label: const Text("Salin Kode", style: TextStyle(color: AppColors.arcaneSilver, fontSize: 12)),
              ),
            ],
          ),
          if (canOpenChat) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReaderChatScreen(initialBooking: item)),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text("Buka Ruang Obrolan Konsultasi"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonPurple,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
          const SizedBox(height: 8),
          const Text(
            "Catatan privasi: isi percakapan live chat dihapus otomatis pada H+3, sementara arsip pesanan ini tetap tersimpan di akunmu.",
            style: TextStyle(color: AppColors.textMuted, fontSize: 10, height: 1.3),
          ),
        ],
      ),
    );
  }
}
