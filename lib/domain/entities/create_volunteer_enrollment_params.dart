class CreateVolunteerEnrollmentParams {
  final int memberId;
  final int volunteerOpportunityId;
  final String? notes;

  const CreateVolunteerEnrollmentParams({
    required this.memberId,
    required this.volunteerOpportunityId,
    this.notes,
  });
}
