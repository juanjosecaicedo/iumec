import 'public_event.dart';

class ChurchPlanningResult {
  final bool enabled;
  final List<String> visibleStatuses;
  final List<PublicEvent> events;
  final String? message;

  const ChurchPlanningResult({
    required this.enabled,
    this.visibleStatuses = const [],
    this.events = const [],
    this.message,
  });

  factory ChurchPlanningResult.fromJson(Map<String, dynamic> json) {
    final enabled = json['enabled'] == true;
    final List<dynamic> rawStatuses = json['visible_statuses'] is List ? json['visible_statuses'] : [];
    final visibleStatuses = rawStatuses.map((s) => s.toString()).toList();

    final List<dynamic> rawEvents = json['data'] is List ? json['data'] : [];
    final events = rawEvents
        .whereType<Map<String, dynamic>>()
        .map((item) => PublicEvent.fromJson(item))
        .toList();

    return ChurchPlanningResult(
      enabled: enabled,
      visibleStatuses: visibleStatuses,
      events: events,
      message: json['message']?.toString(),
    );
  }
}

