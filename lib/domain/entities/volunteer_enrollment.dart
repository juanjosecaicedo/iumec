import 'volunteer_opportunity.dart';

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
  final VolunteerOpportunity? opportunity;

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
    this.opportunity,
  });

  int? get opportunityId => opportunity?.id;

  bool get isActive =>
      status == VolunteerEnrollmentStatus.pending ||
      status == VolunteerEnrollmentStatus.approved ||
      status == VolunteerEnrollmentStatus.completed;

  bool get isCancellable =>
      status == VolunteerEnrollmentStatus.pending ||
      status == VolunteerEnrollmentStatus.approved;
}
