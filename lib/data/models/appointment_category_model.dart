import '../../domain/entities/appointment.dart';

class FullAppointmentCategoryModel extends AppointmentCategory {
  const FullAppointmentCategoryModel({
    required super.id,
    required super.name,
    required super.color,
    super.description,
    super.isActive,
  });

  factory FullAppointmentCategoryModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    return FullAppointmentCategoryModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: attrs['name'] as String? ?? '',
      description: attrs['description'] as String?,
      color: attrs['color'] as String? ?? '#000000',
      isActive: attrs['is_active'] as bool? ?? true,
    );
  }
}
