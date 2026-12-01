class TimezoneService {
  static final TimezoneService instance = TimezoneService._init();
  TimezoneService._init();

  // Supported Timezones: WIB (UTC+7), WITA (UTC+8), WIT (UTC+9), London GMT (UTC+0)
  static const List<String> supportedTimezones = ['WIB', 'WITA', 'WIT', 'London (GMT)'];

  static int getUtcOffsetHours(String tz) {
    if (tz.contains('WITA')) return 8;
    if (tz.contains('WIT')) return 9;
    if (tz.contains('London') || tz.contains('GMT')) return 0;
    return 7; // WIB default
  }

  // Convert time string "HH:mm" from WIB to target timezone
  String convertFromWib(String wibTimeStr, String targetTz) {
    try {
      final parts = wibTimeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      const wibOffset = 7;
      final targetOffset = getUtcOffsetHours(targetTz);
      final diff = targetOffset - wibOffset;

      int newHour = (hour + diff) % 24;
      if (newHour < 0) newHour += 24;

      final hourStr = newHour.toString().padLeft(2, '0');
      final minStr = minute.toString().padLeft(2, '0');
      return '$hourStr:$minStr $targetTz';
    } catch (_) {
      return '$wibTimeStr $targetTz';
    }
  }

  // Get formatted time string in user timezone without trailing timezone label
  String convertTimeOnly(String wibTimeStr, String targetTz) {
    try {
      final parts = wibTimeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      const wibOffset = 7;
      final targetOffset = getUtcOffsetHours(targetTz);
      final diff = targetOffset - wibOffset;

      int newHour = (hour + diff) % 24;
      if (newHour < 0) newHour += 24;

      final hourStr = newHour.toString().padLeft(2, '0');
      final minStr = minute.toString().padLeft(2, '0');
      return '$hourStr:$minStr';
    } catch (_) {
      return wibTimeStr;
    }
  }

  // Format a single 30-minute slot as "HH:mm - HH:mm" in target timezone
  String formatSlotRange(String startWib, String targetTz, {int slotMinutes = 30}) {
    try {
      final parts = startWib.split(':');
      final startHour = int.parse(parts[0]);
      final startMinute = int.parse(parts[1]);

      final startDt = DateTime(2026, 1, 1, startHour, startMinute);
      final endDt = startDt.add(Duration(minutes: slotMinutes));
      final endWib = '${endDt.hour.toString().padLeft(2, '0')}:${endDt.minute.toString().padLeft(2, '0')}';

      final convertedStart = convertTimeOnly(startWib, targetTz);
      final convertedEnd = convertTimeOnly(endWib, targetTz);
      return '$convertedStart - $convertedEnd';
    } catch (_) {
      return startWib;
    }
  }

  // Convert for specific user timezone display
  String formatForUserTimezone(String wibTimeStr, String userTimezone) {
    return convertFromWib(wibTimeStr, userTimezone);
  }

  // Calculate session time range block (e.g. 21:00 - 22:00 WIB) based on start slot, duration, and session count
  String calculateTimeRange({
    required String startWib,
    required int durationMinutesPerSession,
    required int sessionsCount,
    required String targetTz,
  }) {
    try {
      final parts = startWib.split(':');
      final startHour = int.parse(parts[0]);
      final startMinute = int.parse(parts[1]);

      final totalMinutes = durationMinutesPerSession * sessionsCount;

      final startDateTimeWib = DateTime(2026, 1, 1, startHour, startMinute);
      final endDateTimeWib = startDateTimeWib.add(Duration(minutes: totalMinutes));

      final endWibStr =
          "${endDateTimeWib.hour.toString().padLeft(2, '0')}:${endDateTimeWib.minute.toString().padLeft(2, '0')}";

      final convertedStart = convertTimeOnly(startWib, targetTz);
      final convertedEnd = convertTimeOnly(endWibStr, targetTz);

      return "$convertedStart - $convertedEnd $targetTz";
    } catch (_) {
      return "$startWib $targetTz";
    }
  }

  // Get comparative times
  Map<String, String> getAllZoneTimes(String wibTimeStr) {
    return {
      'WIB': '$wibTimeStr WIB',
      'WITA': convertFromWib(wibTimeStr, 'WITA'),
      'WIT': convertFromWib(wibTimeStr, 'WIT'),
      'London': convertFromWib(wibTimeStr, 'London (GMT)'),
    };
  }

  // Sesi 1: 00:00 - 03:00 (interval 30 menit -> 6 blok)
  static const List<Map<String, String>> session1Slots = [
    {'wib': '00:00', 'period': 'Sesi 1', 'icon': '🔮'},
    {'wib': '00:30', 'period': 'Sesi 1', 'icon': '🔮'},
    {'wib': '01:00', 'period': 'Sesi 1', 'icon': '🕯️'},
    {'wib': '01:30', 'period': 'Sesi 1', 'icon': '🕯️'},
    {'wib': '02:00', 'period': 'Sesi 1', 'icon': '🕯️'},
    {'wib': '02:30', 'period': 'Sesi 1', 'icon': '🕊️'},
  ];

  // Sesi 2: 21:00 - 00:00 (interval 30 menit -> 6 blok)
  static const List<Map<String, String>> session2Slots = [
    {'wib': '21:00', 'period': 'Sesi 2', 'icon': '🌙'},
    {'wib': '21:30', 'period': 'Sesi 2', 'icon': '🌙'},
    {'wib': '22:00', 'period': 'Sesi 2', 'icon': '🌌'},
    {'wib': '22:30', 'period': 'Sesi 2', 'icon': '🌌'},
    {'wib': '23:00', 'period': 'Sesi 2', 'icon': '✨'},
    {'wib': '23:30', 'period': 'Sesi 2', 'icon': '✨'},
  ];

  static const List<Map<String, String>> sessionSlots = [
    ...session1Slots,
    ...session2Slots,
  ];

  static List<String> get availableSlotTimesWib =>
      sessionSlots.map((s) => s['wib']!).toList();

  /// Whether Sesi 1 (00:00 - 03:00) should be displayed for [selectedDate]
  /// relative to the user's current local [now].
  /// If user opens app during daytime/evening (>= 03:00) on today's date, Sesi 1 is hidden.
  bool shouldShowSession1ForDate(DateTime selectedDate, DateTime now) {
    final selDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
    final today = DateTime(now.year, now.month, now.day);
    if (selDay.isAfter(today)) return true;
    if (selDay.isBefore(today)) return false;
    return now.hour < 3;
  }

  /// Whether a specific slot on [selectedDate] has already passed according to [now].
  bool isSlotMissed(String slotWib, DateTime selectedDate, DateTime now) {
    final selDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
    final today = DateTime(now.year, now.month, now.day);
    if (selDay.isAfter(today)) return false;
    if (selDay.isBefore(today)) return true;

    try {
      final parts = slotWib.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final slotStart = DateTime(now.year, now.month, now.day, hour, minute);
      return !slotStart.isAfter(now);
    } catch (_) {
      return false;
    }
  }

  /// Calculates how many 30-minute blocks are required for a booking.
  /// E.g., Full Life Reading (60 min) * 1 session = 2 blocks; 30 min * 2 sessions = 2 blocks.
  static int calculateBlocksNeeded(int durationMinutesPerSession, int sessionsCount) {
    final totalMinutes = durationMinutesPerSession * sessionsCount;
    return (totalMinutes / 30).ceil().clamp(1, 12);
  }

  /// Instance method: calculates consecutive 30-minute slots blocked within the same session.
  List<String> getSlotsForSession(
    String startWib,
    int sessionsCount, {
    int durationMinutesPerSession = 30,
  }) {
    return calculateSlotsForSession(
      startWib,
      sessionsCount,
      durationMinutesPerSession: durationMinutesPerSession,
    );
  }

  /// Returns consecutive 30-minute slots within the same session (Sesi 1 or Sesi 2).
  /// Never crosses between Sesi 1 (00:00-03:00) and Sesi 2 (21:00-00:00).
  static List<String> calculateSlotsForSession(
    String startWib,
    int sessionsCount, {
    int durationMinutesPerSession = 30,
  }) {
    final blocksNeeded = calculateBlocksNeeded(durationMinutesPerSession, sessionsCount);

    final s1Times = session1Slots.map((s) => s['wib']!).toList();
    final s2Times = session2Slots.map((s) => s['wib']!).toList();

    List<String> sessionList;
    int startIndex = s1Times.indexOf(startWib);
    if (startIndex != -1) {
      sessionList = s1Times;
    } else {
      startIndex = s2Times.indexOf(startWib);
      if (startIndex == -1) return [startWib];
      sessionList = s2Times;
    }

    final result = <String>[];
    for (int i = 0; i < blocksNeeded; i++) {
      final idx = startIndex + i;
      if (idx < sessionList.length) {
        result.add(sessionList[idx]);
      }
    }
    return result;
  }
}
