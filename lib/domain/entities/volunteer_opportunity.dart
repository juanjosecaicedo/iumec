enum VolunteerOpportunityStatus {
  open,
  closed,
  completed;

  static VolunteerOpportunityStatus fromValue(String v) =>
      VolunteerOpportunityStatus.values.firstWhere(
        (e) => e.name == v,
        orElse: () => VolunteerOpportunityStatus.open,
      );
}

class VolunteerOpportunity {
  final int id;
  final String title;
  final String? description;
  final List<String> requiredSkills;
  final String? timeCommitment;
  final DateTime? startDate;
  final DateTime? endDate;
  final int volunteersNeeded;
  final VolunteerOpportunityStatus status;
  final String statusLabel;
  final int enrolledCount;
  final int spotsRemaining;
  final bool isFull;

  const VolunteerOpportunity({
    required this.id,
    required this.title,
    required this.requiredSkills,
    required this.volunteersNeeded,
    required this.status,
    required this.statusLabel,
    required this.enrolledCount,
    required this.spotsRemaining,
    required this.isFull,
    this.description,
    this.timeCommitment,
    this.startDate,
    this.endDate,
  });
}
