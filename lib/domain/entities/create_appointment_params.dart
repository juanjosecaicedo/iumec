class CreateAppointmentParams {
  final int memberId;
  final int appointmentCategoryId;
  final String type;
  final DateTime scheduledAt;
  final String? notes;
  final String? location;
  final String? meetingLink;

  const CreateAppointmentParams({
    required this.memberId,
    required this.appointmentCategoryId,
    required this.type,
    required this.scheduledAt,
    this.notes,
    this.location,
    this.meetingLink,
  });
}
