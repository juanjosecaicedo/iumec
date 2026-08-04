import '../../domain/entities/volunteer_opportunity.dart';

class VolunteerOpportunityModel extends VolunteerOpportunity {
  const VolunteerOpportunityModel({
    required super.id,
    required super.title,
    required super.requiredSkills,
    required super.volunteersNeeded,
    required super.status,
    required super.statusLabel,
    required super.enrolledCount,
    required super.spotsRemaining,
    required super.isFull,
    super.description,
    super.timeCommitment,
    super.startDate,
    super.endDate,
  });

  static DateTime? _parseDate(String? raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  }

  factory VolunteerOpportunityModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final skillsRaw = attrs['required_skills'] as List<dynamic>? ?? [];

    return VolunteerOpportunityModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      title: attrs['title'] as String? ?? '',
      description: attrs['description'] as String?,
      requiredSkills: skillsRaw.map((e) => e.toString()).toList(),
      timeCommitment: attrs['time_commitment'] as String?,
      startDate: _parseDate(attrs['start_date'] as String?),
      endDate: _parseDate(attrs['end_date'] as String?),
      volunteersNeeded: (attrs['volunteers_needed'] as num?)?.toInt() ?? 0,
      status: VolunteerOpportunityStatus.fromValue(
        attrs['status'] as String? ?? 'open',
      ),
      statusLabel: attrs['status_label'] as String? ?? '',
      enrolledCount: (attrs['enrolled_count'] as num?)?.toInt() ?? 0,
      spotsRemaining: (attrs['spots_remaining'] as num?)?.toInt() ?? 0,
      isFull: attrs['is_full'] as bool? ?? false,
    );
  }
}
