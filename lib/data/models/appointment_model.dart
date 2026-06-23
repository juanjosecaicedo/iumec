import '../../domain/entities/appointment.dart';

class AssigneeSummaryModel extends AssigneeSummary {
  const AssigneeSummaryModel({
    required super.id,
    required super.fullName,
    super.email,
    super.phone,
    super.isPastor,
  });

  factory AssigneeSummaryModel.fromJson(Map<String, dynamic> json) {
    // API returns flat object: {id, first_name, last_name, email, phone, is_pastor}
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final fullName = attrs['full_name'] as String? ??
        '${attrs['first_name'] ?? ''} ${attrs['last_name'] ?? ''}'.trim();
    return AssigneeSummaryModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      fullName: fullName,
      email: attrs['email'] as String?,
      phone: attrs['phone'] as String?,
      isPastor: attrs['is_pastor'] as bool? ?? false,
    );
  }
}

class AppointmentCategoryModel extends AppointmentCategory {
  const AppointmentCategoryModel({
    required super.id,
    required super.name,
    required super.color,
    super.description,
    super.isActive,
  });

  factory AppointmentCategoryModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    return AppointmentCategoryModel(
      id: (json['id'] as Object?) != null
          ? int.tryParse(json['id'].toString()) ?? 0
          : 0,
      name: attrs['name'] as String? ?? '',
      description: attrs['description'] as String?,
      color: attrs['color'] as String? ?? '#000000',
      isActive: attrs['is_active'] as bool? ?? true,
    );
  }
}

class AppointmentModel extends Appointment {
  const AppointmentModel({
    required super.id,
    required super.memberId,
    required super.type,
    required super.typeLabel,
    required super.status,
    required super.statusLabel,
    required super.scheduledAt,
    super.categoryId,
    super.assigneeId,
    super.notes,
    super.location,
    super.meetingLink,
    super.rejectionReason,
    super.absenceReason,
    super.confirmedAt,
    super.cancelledAt,
    super.assignee,
    super.category,
  });

  static DateTime? _parseDate(String? raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  }

  factory AppointmentModel.fromJson(
    Map<String, dynamic> json, {
    required int memberId,
  }) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final id = int.tryParse(json['id'].toString()) ?? 0;

    // Both category and assignee are wrapped in an extra {"data": ...} key
    final rawCategoryWrapper = attrs['category'] as Map<String, dynamic>?;
    final rawCategory =
        rawCategoryWrapper?['data'] as Map<String, dynamic>?;

    final rawAssigneeWrapper = attrs['assignee'] as Map<String, dynamic>?;
    final rawAssignee =
        rawAssigneeWrapper?['data'] as Map<String, dynamic>?;

    AppointmentCategoryModel? category;
    if (rawCategory != null) {
      category = AppointmentCategoryModel.fromJson(rawCategory);
    }

    AssigneeSummaryModel? assignee;
    if (rawAssignee != null) {
      assignee = AssigneeSummaryModel.fromJson(rawAssignee);
    }

    return AppointmentModel(
      id: id,
      memberId: memberId,
      categoryId: category?.id,
      assigneeId: assignee?.id,
      type: AppointmentType.fromValue(attrs['type'] as String? ?? 'in_person'),
      typeLabel: attrs['type_label'] as String? ?? '',
      status: AppointmentStatus.fromValue(
          attrs['status'] as String? ?? 'pending'),
      statusLabel: attrs['status_label'] as String? ?? '',
      scheduledAt:
          _parseDate(attrs['scheduled_at'] as String?) ?? DateTime.now(),
      notes: attrs['notes'] as String?,
      location: attrs['location'] as String?,
      meetingLink: attrs['meeting_link'] as String?,
      rejectionReason: attrs['rejection_reason'] as String?,
      absenceReason: attrs['absence_reason'] as String?,
      confirmedAt: _parseDate(attrs['confirmed_at'] as String?),
      cancelledAt: _parseDate(attrs['cancelled_at'] as String?),
      assignee: assignee,
      category: category,
    );
  }
}
