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
  final int id;
  final String name;
  final String? description;
  final int day;
  final String startTime;
  final String endTime;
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
    this.churchId,
    this.latitude,
    this.longitude,
  });
}

class AutoAttendanceEventTarget {
  final int id;
  final String title;
  final String? description;
  final String? category;
  final String? location;
  final String? locationType;
  final DateTime? startDate;
  final DateTime? endDate;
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
    this.churchId,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;
}

class AutoAttendanceContext {
  final bool enabled;
  final int radiusMeters;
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
