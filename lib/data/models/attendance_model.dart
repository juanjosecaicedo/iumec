import '../../domain/entities/attendance.dart';

DateTime? _parseDate(String? raw) {
  if (raw == null) return null;
  return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
}

class PendingEventModel extends PendingEvent {
  const PendingEventModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.status,
    super.startDate,
    super.endDate,
    super.location,
    super.expectedAttendees,
    super.churchId,
  });

  factory PendingEventModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    return PendingEventModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      title: attrs['title'] as String? ?? '',
      description: attrs['description'] as String? ?? '',
      category: attrs['category'] as String? ?? '',
      status: attrs['status'] as String? ?? '',
      startDate: _parseDate(attrs['start_date'] as String?),
      endDate: _parseDate(attrs['end_date'] as String?),
      location: attrs['location'] as String?,
      expectedAttendees: (attrs['expected_attendees'] as num?)?.toInt(),
      churchId: (attrs['church_id'] as num?)?.toInt(),
    );
  }
}

class PendingServiceModel extends PendingService {
  const PendingServiceModel({
    required super.id,
    required super.name,
    required super.startTime,
    required super.endTime,
    required super.day,
    super.description,
    super.expectedAttendees,
    super.targetAudience = 'general',
  });

  factory PendingServiceModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    return PendingServiceModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: attrs['name'] as String? ?? '',
      startTime: attrs['start_time'] as String? ?? '',
      endTime: attrs['end_time'] as String? ?? '',
      day: (attrs['day'] as num?)?.toInt() ?? 0,
      description: attrs['description'] as String?,
      expectedAttendees: (attrs['expected_attendees'] as num?)?.toInt(),
      targetAudience: (attrs['target_audience'] as String?) ?? 'general',
    );
  }
}

class AttendanceEventSummaryModel extends AttendanceEventSummary {
  const AttendanceEventSummaryModel({super.title, super.description});

  factory AttendanceEventSummaryModel.fromJson(Map<String, dynamic> json) =>
      AttendanceEventSummaryModel(
        title: json['title'] as String?,
        description: json['description'] as String?,
      );
}

class AttendanceServiceSummaryModel extends AttendanceServiceSummary {
  const AttendanceServiceSummaryModel({super.name, super.description});

  factory AttendanceServiceSummaryModel.fromJson(Map<String, dynamic> json) =>
      AttendanceServiceSummaryModel(
        name: json['name'] as String?,
        description: json['description'] as String?,
      );
}

class AttendanceModel extends Attendance {
  const AttendanceModel({
    required super.id,
    required super.memberId,
    required super.date,
    super.serviceId,
    super.eventId,
    super.event,
    super.service,
  });

  // The API wraps nested relationships as either a flat object or
  // `{"data": {...}}`, depending on the endpoint.
  static Map<String, dynamic>? _unwrap(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final data = raw['data'];
    if (data is Map<String, dynamic>) return data;
    return raw;
  }

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final id = int.tryParse(json['id'].toString()) ?? 0;

    final rawEvent = _unwrap(attrs['event']);
    final rawService = _unwrap(attrs['service']);

    return AttendanceModel(
      id: id,
      memberId: (attrs['member_id'] as num?)?.toInt() ?? 0,
      serviceId: (attrs['service_id'] as num?)?.toInt(),
      eventId: (attrs['event_id'] as num?)?.toInt(),
      date: DateTime.tryParse(attrs['date'] as String? ?? '') ?? DateTime.now(),
      event: rawEvent != null
          ? AttendanceEventSummaryModel.fromJson(rawEvent)
          : null,
      service: rawService != null
          ? AttendanceServiceSummaryModel.fromJson(rawService)
          : null,
    );
  }
}
