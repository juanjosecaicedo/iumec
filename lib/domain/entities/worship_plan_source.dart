/// Something that can still be planned: an event or one date of a weekly service.
class WorshipPlanSource {
  final bool isEvent;
  final int? eventId;
  final int? serviceId;
  final String date;
  final String title;
  final DateTime startsAt;

  const WorshipPlanSource({
    required this.isEvent,
    this.eventId,
    this.serviceId,
    required this.date,
    required this.title,
    required this.startsAt,
  });
}
