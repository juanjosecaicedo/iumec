class CreateAttendanceParams {
  final int memberId;
  final int? eventId;
  final int? serviceId;
  final DateTime? date;

  const CreateAttendanceParams({
    required this.memberId,
    this.eventId,
    this.serviceId,
    this.date,
  });
}
