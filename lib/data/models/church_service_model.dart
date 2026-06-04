import '../../domain/entities/church_service.dart';

class ChurchServiceModel extends ChurchService {
  const ChurchServiceModel({
    required super.id,
    required super.name,
    required super.startTime,
    required super.endTime,
    required super.day,
    super.description,
    super.expectedAttendees,
  });

  factory ChurchServiceModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? {};
    return ChurchServiceModel(
      id: json['id'] as String,
      name: attrs['name'] as String? ?? 'Servicio',
      startTime: attrs['start_time'] as String? ?? '00:00:00',
      endTime: attrs['end_time'] as String? ?? '00:00:00',
      day: (attrs['day'] as num?)?.toInt() ?? 1,
      description: attrs['description'] as String?,
      expectedAttendees: (attrs['expected_attendees'] as num?)?.toInt(),
    );
  }
}
