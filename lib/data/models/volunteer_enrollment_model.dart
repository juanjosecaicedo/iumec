import '../../domain/entities/volunteer_enrollment.dart';

class VolunteerEnrollmentModel extends VolunteerEnrollment {
  const VolunteerEnrollmentModel({
    required super.id,
    required super.status,
    required super.statusLabel,
    required super.enrolledAt,
    super.approvedAt,
    super.rejectedAt,
    super.rejectionReason,
    super.withdrawnAt,
    super.notes,
    super.opportunityId,
    super.opportunityTitle,
    super.opportunityStartDate,
  });

  static DateTime? _parseDate(String? raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  }

  factory VolunteerEnrollmentModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;

    // The related opportunity may (or may not) come nested, mirroring the
    // category/assignee nesting used by appointments. Parsed defensively:
    // if the backend omits it, the fields below simply stay null and the
    // UI falls back to the server's validation as the source of truth.
    final oppWrapper = attrs['volunteer_opportunity'] as Map<String, dynamic>?;
    final opp = (oppWrapper?['data'] as Map<String, dynamic>?) ?? oppWrapper;
    final oppAttrs = (opp?['attributes'] as Map<String, dynamic>?) ?? opp;

    return VolunteerEnrollmentModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      status: VolunteerEnrollmentStatus.fromValue(
        attrs['status'] as String? ?? 'pending',
      ),
      statusLabel: attrs['status_label'] as String? ?? '',
      enrolledAt: _parseDate(attrs['enrolled_at'] as String?) ?? DateTime.now(),
      approvedAt: _parseDate(attrs['approved_at'] as String?),
      rejectedAt: _parseDate(attrs['rejected_at'] as String?),
      rejectionReason: attrs['rejection_reason'] as String?,
      withdrawnAt: _parseDate(attrs['withdrawn_at'] as String?),
      notes: attrs['notes'] as String?,
      opportunityId: opp != null
          ? int.tryParse(opp['id'].toString())
          : (attrs['volunteer_opportunity_id'] as num?)?.toInt(),
      opportunityTitle: oppAttrs?['title'] as String?,
      opportunityStartDate: _parseDate(oppAttrs?['start_date'] as String?),
    );
  }
}
