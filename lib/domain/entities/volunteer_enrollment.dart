enum VolunteerEnrollmentStatus {
  pending,
  approved,
  rejected,
  waitlisted,
  withdrawn,
  completed;

  static VolunteerEnrollmentStatus fromValue(String v) =>
      VolunteerEnrollmentStatus.values.firstWhere(
        (e) => e.name == v,
        orElse: () => VolunteerEnrollmentStatus.pending,
      );
}

class VolunteerEnrollment {
  final int id;
  final VolunteerEnrollmentStatus status;
  final String statusLabel;
  final DateTime enrolledAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? rejectionReason;
  final DateTime? withdrawnAt;
  final String? notes;
  final int? opportunityId;
  final String? opportunityTitle;
  final DateTime? opportunityStartDate;

  const VolunteerEnrollment({
    required this.id,
    required this.status,
    required this.statusLabel,
    required this.enrolledAt,
    this.approvedAt,
    this.rejectedAt,
    this.rejectionReason,
    this.withdrawnAt,
    this.notes,
    this.opportunityId,
    this.opportunityTitle,
    this.opportunityStartDate,
  });

  bool get isActive =>
      status == VolunteerEnrollmentStatus.pending ||
      status == VolunteerEnrollmentStatus.approved ||
      status == VolunteerEnrollmentStatus.completed;

  bool get isCancellable =>
      status == VolunteerEnrollmentStatus.pending ||
      status == VolunteerEnrollmentStatus.approved;
}
