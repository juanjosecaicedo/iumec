import '../../domain/entities/auto_attendance_context.dart';
import 'attendance_model.dart';

double? _toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim());
  return null;
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? fallback;
  return fallback;
}

bool _toBool(dynamic v, [bool fallback = false]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.trim().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
  }
  return fallback;
}

DateTime? _parseDate(String? raw) {
  if (raw == null) return null;
  return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
}

class AutoAttendanceChurchContextModel extends AutoAttendanceChurchContext {
  const AutoAttendanceChurchContextModel({
    required super.id,
    required super.name,
    super.address,
    super.city,
    super.latitude,
    super.longitude,
  });

  factory AutoAttendanceChurchContextModel.fromJson(Map<String, dynamic> json) {
    return AutoAttendanceChurchContextModel(
      id: _toInt(json['id']),
      name: json['name'] as String? ?? 'Iglesia',
      address: json['address'] as String?,
      city: json['city'] as String?,
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }
}

class AutoAttendanceServiceTargetModel extends AutoAttendanceServiceTarget {
  const AutoAttendanceServiceTargetModel({
    required super.id,
    required super.name,
    super.description,
    required super.day,
    required super.startTime,
    required super.endTime,
    super.isActiveNowFromServer,
    super.churchId,
    super.latitude,
    super.longitude,
  });

  factory AutoAttendanceServiceTargetModel.fromJson(Map<String, dynamic> json) {
    return AutoAttendanceServiceTargetModel(
      id: _toInt(json['id']),
      name: json['name'] as String? ?? 'Servicio',
      description: json['description'] as String?,
      day: _toInt(json['day']),
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      isActiveNowFromServer: json.containsKey('is_active_now')
          ? _toBool(json['is_active_now'])
          : null,
      churchId: json['church_id'] != null ? _toInt(json['church_id']) : null,
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }
}

class AutoAttendanceEventTargetModel extends AutoAttendanceEventTarget {
  const AutoAttendanceEventTargetModel({
    required super.id,
    required super.title,
    super.description,
    super.category,
    super.location,
    super.locationType,
    super.startDate,
    super.endDate,
    super.isActiveNowFromServer,
    super.churchId,
    super.latitude,
    super.longitude,
  });

  factory AutoAttendanceEventTargetModel.fromJson(Map<String, dynamic> json) {
    return AutoAttendanceEventTargetModel(
      id: _toInt(json['id']),
      title: json['title'] as String? ?? 'Evento',
      description: json['description'] as String?,
      category: json['category'] as String?,
      location: json['location'] as String?,
      locationType: json['location_type'] as String?,
      startDate: _parseDate(json['start_date'] as String?),
      endDate: _parseDate(json['end_date'] as String?),
      isActiveNowFromServer: json.containsKey('is_active_now')
          ? _toBool(json['is_active_now'])
          : null,
      churchId: json['church_id'] != null ? _toInt(json['church_id']) : null,
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }
}

class AutoAttendanceContextModel extends AutoAttendanceContext {
  const AutoAttendanceContextModel({
    required super.enabled,
    required super.radiusMeters,
    super.earlyArrivalMinutes,
    required super.servicesEnabled,
    required super.eventsEnabled,
    required super.todayDate,
    required super.todayDayOfWeek,
    super.church,
    super.pendingServicesToday,
    super.pendingEventsToday,
  });

  factory AutoAttendanceContextModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final rawChurch = data['church'] as Map<String, dynamic>?;
    final rawServices = data['pending_services_today'] as List<dynamic>? ?? [];
    final rawEvents = data['pending_events_today'] as List<dynamic>? ?? [];

    return AutoAttendanceContextModel(
      enabled: _toBool(data['enabled']),
      radiusMeters: _toInt(data['radius_meters'], 100),
      earlyArrivalMinutes: _toInt(data['early_arrival_minutes'], 15),
      servicesEnabled: _toBool(data['services_enabled'], true),
      eventsEnabled: _toBool(data['events_enabled'], true),
      todayDate: data['today_date'] as String? ?? '',
      todayDayOfWeek: _toInt(data['today_day_of_week'], DateTime.now().weekday),
      church: rawChurch != null
          ? AutoAttendanceChurchContextModel.fromJson(rawChurch)
          : null,
      pendingServicesToday: rawServices
          .whereType<Map<String, dynamic>>()
          .map(AutoAttendanceServiceTargetModel.fromJson)
          .toList(),
      pendingEventsToday: rawEvents
          .whereType<Map<String, dynamic>>()
          .map(AutoAttendanceEventTargetModel.fromJson)
          .toList(),
    );
  }
}

class AutoAttendanceCheckInResultModel extends AutoAttendanceCheckInResult {
  const AutoAttendanceCheckInResultModel({
    required super.registeredCount,
    required super.radiusMeters,
    required super.attendances,
    required super.message,
  });

  factory AutoAttendanceCheckInResultModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final rawAttendances = data['attendances'] as List<dynamic>? ?? [];

    return AutoAttendanceCheckInResultModel(
      registeredCount: _toInt(data['registered_count']),
      radiusMeters: _toInt(data['radius_meters'], 100),
      attendances: rawAttendances
          .whereType<Map<String, dynamic>>()
          .map(AttendanceModel.fromJson)
          .toList(),
      message: json['message'] as String? ?? '',
    );
  }
}
