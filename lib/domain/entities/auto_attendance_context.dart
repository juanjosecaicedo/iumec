import 'attendance.dart';

class AutoAttendanceChurchContext {
  final int id;
  final String name;
  final String? address;
  final String? city;
  final double? latitude;
  final double? longitude;

  const AutoAttendanceChurchContext({
    required this.id,
    required this.name,
    this.address,
    this.city,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;
}

class AutoAttendanceServiceTarget {
  static const int defaultEarlyArrivalGraceMinutes = 15;

  final int id;
  final String name;
  final String? description;
  final int day;
  final String startTime;
  final String endTime;
  final bool? isActiveNowFromServer;
  final int? churchId;
  final double? latitude;
  final double? longitude;

  const AutoAttendanceServiceTarget({
    required this.id,
    required this.name,
    this.description,
    required this.day,
    required this.startTime,
    required this.endTime,
    this.isActiveNowFromServer,
    this.churchId,
    this.latitude,
    this.longitude,
  });

  DateTime? windowStartFor(
    DateTime reference, {
    int earlyMinutes = defaultEarlyArrivalGraceMinutes,
  }) {
    final start = _parseTime(reference, startTime);
    if (start == null) return null;
    return start.subtract(Duration(minutes: earlyMinutes));
  }

  DateTime? windowEndFor(DateTime reference) {
    final start = _parseTime(reference, startTime);
    if (start == null) return null;
    final end = _parseTime(reference, endTime);
    if (end == null || !end.isAfter(start)) {
      return start.add(const Duration(hours: 3));
    }
    return end;
  }

  bool isActiveAt(
    DateTime now, {
    int earlyMinutes = defaultEarlyArrivalGraceMinutes,
  }) {
    if (day != 0 && day != now.weekday) return false;
    final wStart = windowStartFor(now, earlyMinutes: earlyMinutes);
    final wEnd = windowEndFor(now);
    if (wStart == null || wEnd == null) {
      return isActiveNowFromServer ?? true;
    }
    return !now.isBefore(wStart) && !now.isAfter(wEnd);
  }

  static DateTime? _parseTime(DateTime base, String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final s = parts.length > 2 ? (int.tryParse(parts[2]) ?? 0) : 0;
    if (h == null || m == null) return null;
    return DateTime(base.year, base.month, base.day, h, m, s);
  }
}

class AutoAttendanceEventTarget {
  static const int defaultEarlyArrivalGraceMinutes = 15;

  final int id;
  final String title;
  final String? description;
  final String? category;
  final String? location;
  final String? locationType;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isActiveNowFromServer;
  final int? churchId;
  final double? latitude;
  final double? longitude;

  const AutoAttendanceEventTarget({
    required this.id,
    required this.title,
    this.description,
    this.category,
    this.location,
    this.locationType,
    this.startDate,
    this.endDate,
    this.isActiveNowFromServer,
    this.churchId,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  DateTime? windowStart({
    int earlyMinutes = defaultEarlyArrivalGraceMinutes,
  }) => startDate?.subtract(Duration(minutes: earlyMinutes));

  DateTime? get windowEnd {
    if (endDate != null) return endDate;
    if (startDate == null) return null;
    return DateTime(
      startDate!.year,
      startDate!.month,
      startDate!.day,
      23,
      59,
      59,
    );
  }

  bool isActiveAt(
    DateTime now, {
    int earlyMinutes = defaultEarlyArrivalGraceMinutes,
  }) {
    final wStart = windowStart(earlyMinutes: earlyMinutes);
    final wEnd = windowEnd;
    if (wStart == null || wEnd == null) {
      return isActiveNowFromServer ?? true;
    }
    return !now.isBefore(wStart) && !now.isAfter(wEnd);
  }
}

class AutoAttendanceContext {
  final bool enabled;
  final int radiusMeters;
  final int earlyArrivalMinutes;
  final bool servicesEnabled;
  final bool eventsEnabled;
  final String todayDate;
  final int todayDayOfWeek;
  final AutoAttendanceChurchContext? church;
  final List<AutoAttendanceServiceTarget> pendingServicesToday;
  final List<AutoAttendanceEventTarget> pendingEventsToday;

  const AutoAttendanceContext({
    required this.enabled,
    required this.radiusMeters,
    this.earlyArrivalMinutes = 15,
    required this.servicesEnabled,
    required this.eventsEnabled,
    required this.todayDate,
    required this.todayDayOfWeek,
    this.church,
    this.pendingServicesToday = const [],
    this.pendingEventsToday = const [],
  });

  bool get hasPendingTargetsToday =>
      (servicesEnabled && pendingServicesToday.isNotEmpty) ||
      (eventsEnabled && pendingEventsToday.isNotEmpty);

  List<AutoAttendanceServiceTarget> activeServicesAt(DateTime now) =>
      servicesEnabled
          ? pendingServicesToday
                .where(
                  (s) => s.isActiveAt(now, earlyMinutes: earlyArrivalMinutes),
                )
                .toList()
          : const [];

  List<AutoAttendanceEventTarget> activeEventsAt(DateTime now) =>
      eventsEnabled
          ? pendingEventsToday
                .where(
                  (e) => e.isActiveAt(now, earlyMinutes: earlyArrivalMinutes),
                )
                .toList()
          : const [];

  DateTime? nextWindowStartAfter(DateTime now) {
    DateTime? earliest;
    if (servicesEnabled) {
      for (final s in pendingServicesToday) {
        final wStart = s.windowStartFor(now, earlyMinutes: earlyArrivalMinutes);
        if (wStart != null && wStart.isAfter(now)) {
          if (earliest == null || wStart.isBefore(earliest)) earliest = wStart;
        }
      }
    }
    if (eventsEnabled) {
      for (final e in pendingEventsToday) {
        final wStart = e.windowStart(earlyMinutes: earlyArrivalMinutes);
        if (wStart != null && wStart.isAfter(now)) {
          if (earliest == null || wStart.isBefore(earliest)) earliest = wStart;
        }
      }
    }
    return earliest;
  }
}

class AutoAttendanceCheckInResult {
  final int registeredCount;
  final int radiusMeters;
  final List<Attendance> attendances;
  final String message;

  const AutoAttendanceCheckInResult({
    required this.registeredCount,
    required this.radiusMeters,
    required this.attendances,
    required this.message,
  });
}
