enum AttendanceTargetType {
  event,
  service;

  static AttendanceTargetType fromValue(String v) =>
      v == 'services' || v == 'service'
      ? AttendanceTargetType.service
      : AttendanceTargetType.event;
}

class PendingEvent {
  final int id;
  final String title;
  final String description;
  final String category;
  final String status;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? location;
  final int? expectedAttendees;
  final int? churchId;

  const PendingEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    this.startDate,
    this.endDate,
    this.location,
    this.expectedAttendees,
    this.churchId,
  });
}

class PendingService {
  final int id;
  final String name;
  final String startTime;
  final String endTime;
  final int day;
  final String? description;
  final int? expectedAttendees;
  final String targetAudience;

  const PendingService({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.day,
    this.description,
    this.expectedAttendees,
    this.targetAudience = 'general',
  });

  bool get isSegmentedAudience => targetAudience != 'general';

  static const Map<int, String> _dayNames = {
    1: 'Lunes',
    2: 'Martes',
    3: 'Miércoles',
    4: 'Jueves',
    5: 'Viernes',
    6: 'Sábado',
    7: 'Domingo',
  };

  String get dayLabel => _dayNames[day] ?? '';
}

class AttendanceEventSummary {
  final String? title;
  final String? description;

  const AttendanceEventSummary({this.title, this.description});
}

class AttendanceServiceSummary {
  final String? name;
  final String? description;

  const AttendanceServiceSummary({this.name, this.description});
}

class Attendance {
  final int id;
  final int memberId;
  final int? serviceId;
  final int? eventId;
  final DateTime date;
  final AttendanceEventSummary? event;
  final AttendanceServiceSummary? service;

  const Attendance({
    required this.id,
    required this.memberId,
    required this.date,
    this.serviceId,
    this.eventId,
    this.event,
    this.service,
  });

  AttendanceTargetType get type => eventId != null
      ? AttendanceTargetType.event
      : AttendanceTargetType.service;

  String get title => event?.title ?? service?.name ?? 'Asistencia';
}
