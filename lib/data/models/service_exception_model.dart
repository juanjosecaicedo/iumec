import '../../domain/entities/service_exception.dart';

class ServiceExceptionModel extends ServiceException {
  const ServiceExceptionModel({
    required super.id,
    required super.exceptionDate,
    required super.type,
    super.replacementEventId,
    super.replacementEventTitle,
    super.overrideStartTime,
    super.overrideEndTime,
    super.suppressReminders = true,
    super.reason,
    super.notes,
  });

  factory ServiceExceptionModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;

    int? parseOptInt(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v.trim());
      return null;
    }

    bool parseBool(dynamic v, [bool fallback = true]) {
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

    String? eventTitle = attrs['replacement_event_title'] as String?;
    final rawEvent = attrs['replacement_event'] ?? json['replacement_event'];
    if (eventTitle == null && rawEvent is Map<String, dynamic>) {
      final evData = (rawEvent['data'] as Map<String, dynamic>?) ?? rawEvent;
      final evAttrs = (evData['attributes'] as Map<String, dynamic>?) ?? evData;
      eventTitle = evAttrs['title'] as String?;
    }

    return ServiceExceptionModel(
      id: (json['id'] ?? attrs['id'] ?? '').toString(),
      exceptionDate: (attrs['exception_date'] as String? ?? '').split('T').first,
      type: attrs['type'] as String? ?? 'cancelled',
      replacementEventId: parseOptInt(attrs['replacement_event_id']),
      replacementEventTitle: eventTitle,
      overrideStartTime: attrs['override_start_time'] as String?,
      overrideEndTime: attrs['override_end_time'] as String?,
      suppressReminders: parseBool(attrs['suppress_reminders']),
      reason: attrs['reason'] as String?,
      notes: attrs['notes'] as String?,
    );
  }
}
