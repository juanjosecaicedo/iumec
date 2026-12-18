import '../../domain/entities/church_service.dart';
import 'service_exception_model.dart';

class ChurchServiceModel extends ChurchService {
  const ChurchServiceModel({
    required super.id,
    required super.name,
    required super.startTime,
    required super.endTime,
    required super.day,
    super.description,
    super.expectedAttendees,
    super.targetAudience = 'general',
    List<ServiceExceptionModel> super.upcomingExceptions = const [],
  });

  factory ChurchServiceModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final rawExceptions =
        attrs['upcoming_exceptions'] ?? json['upcoming_exceptions'];

    List<ServiceExceptionModel> parsedExceptions = const [];
    if (rawExceptions is List) {
      parsedExceptions = rawExceptions
          .whereType<Map<String, dynamic>>()
          .map(ServiceExceptionModel.fromJson)
          .toList();
    } else if (rawExceptions is Map<String, dynamic> &&
        rawExceptions['data'] is List) {
      parsedExceptions = (rawExceptions['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ServiceExceptionModel.fromJson)
          .toList();
    }

    return ChurchServiceModel(
      id: (json['id'] ?? attrs['id'] ?? '').toString(),
      name: attrs['name'] as String? ?? 'Servicio',
      startTime: attrs['start_time'] as String? ?? '00:00:00',
      endTime: attrs['end_time'] as String? ?? '00:00:00',
      day: (attrs['day'] as num?)?.toInt() ?? 1,
      description: attrs['description'] as String?,
      expectedAttendees: (attrs['expected_attendees'] as num?)?.toInt(),
      targetAudience: (attrs['target_audience'] as String?) ?? 'general',
      upcomingExceptions: parsedExceptions,
    );
  }
}
