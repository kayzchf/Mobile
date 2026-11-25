/// Jadwal Praktik Malam & Utilitas Slot Konsultasi ARCANOVA (Standar Tunggal WIB).
/// Jam praktik resmi Tarot Reader: 21:00 - 03:00 WIB (13 slot, interval 30 menit).
class TimezoneService {
  static final TimezoneService instance = TimezoneService._init();
  TimezoneService._init();

  static const String operationalHoursLabel = '21:00 - 03:00 WIB';

  /// 13 slot waktu malam standar (21:00 hingga 03:00 WIB, interval 30 menit).
  static const List<Map<String, String>> sessionSlots = [
    {'wib': '21:00', 'period': 'Malam', 'icon': '🌙'},
    {'wib': '21:30', 'period': 'Malam', 'icon': '🌙'},
    {'wib': '22:00', 'period': 'Malam', 'icon': '✨'},
    {'wib': '22:30', 'period': 'Malam', 'icon': '✨'},
    {'wib': '23:00', 'period': 'Larut', 'icon': '🌌'},
    {'wib': '23:30', 'period': 'Larut', 'icon': '🌌'},
    {'wib': '00:00', 'period': 'Tengah Malam', 'icon': '🔮'},
    {'wib': '00:30', 'period': 'Tengah Malam', 'icon': '🔮'},
    {'wib': '01:00', 'period': 'Dini Hari', 'icon': '🌠'},
    {'wib': '01:30', 'period': 'Dini Hari', 'icon': '🌠'},
    {'wib': '02:00', 'period': 'Dini Hari', 'icon': '🦉'},
    {'wib': '02:30', 'period': 'Dini Hari', 'icon': '🦉'},
    {'wib': '03:00', 'period': 'Penutup', 'icon': '🌙'},
  ];

  /// Mengembalikan waktu saat ini dalam WIB (UTC+7).
  DateTime nowWib([DateTime? referenceUtc]) {
    final utc = (referenceUtc ?? DateTime.now()).toUtc();
    return utc.add(const Duration(hours: 7));
  }

  /// Mengecek apakah waktu saat ini berada dalam jam praktik resmi 21:00 - 03:00 WIB.
  bool isOperationalHoursWib([DateTime? referenceUtc]) {
    final current = nowWib(referenceUtc);
    return current.hour >= 21 || current.hour < 3;
  }

  /// Mengembalikan daftar slot berurutan (Sequential Auto-Blocking) mulai dari [startWib].
  List<String> getSlotsForSession(String startWib, int sessionsCount) {
    final startIdx = sessionSlots.indexWhere((s) => s['wib'] == startWib);
    if (startIdx == -1 || sessionsCount <= 0) return [];

    final List<String> slots = [];
    for (int i = 0; i < sessionsCount; i++) {
      final idx = startIdx + i;
      if (idx < sessionSlots.length) {
        slots.add(sessionSlots[idx]['wib']!);
      }
    }
    return slots;
  }

  /// Menghitung rentang waktu lengkap WIB (contoh: "21:00 - 22:30 WIB").
  String calculateTimeRangeWib({
    required String startWib,
    required int durationMinutesPerSession,
    required int sessionsCount,
  }) {
    final parts = startWib.split(':');
    final startHour = int.parse(parts[0]);
    final startMinute = int.parse(parts[1]);

    final startTotal = startHour * 60 + startMinute;
    final endTotal = (startTotal + durationMinutesPerSession * sessionsCount) % (24 * 60);
    final endHour = endTotal ~/ 60;
    final endMinute = endTotal % 60;

    final startStr = '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}';
    final endStr = '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';
    return '$startStr - $endStr WIB';
  }
}
