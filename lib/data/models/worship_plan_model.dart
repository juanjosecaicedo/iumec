import '../../core/utils/worship_date_format.dart';
import '../../domain/entities/worship_plan_source.dart';
import '../../domain/entities/worship_plan_summary.dart';
import 'worship_organize_json.dart';

abstract final class WorshipPlanModel {
  static WorshipPlanSummary fromJson(Map<String, dynamic> json) {
    final a = organizeAttrs(json);
    final people = a['assignments'];
    final ends = a['ends_at'];
    return WorshipPlanSummary(
      id: organizeInt(json['id']),
      title: '${a['title'] ?? ''}',
      startsAt: parseWorshipDateTime('${a['starts_at']}'),
      endsAt: ends is String ? parseWorshipDateTime(ends) : null,
      state: a['status'] == 'published'
          ? WorshipPlanState.published
          : WorshipPlanState.draft,
      assignmentsCount: organizeInt(
        a['assignments_count'],
        people is List ? people.length : 0,
      ),
      people: people is List
          ? people.whereType<Map<String, dynamic>>().map(person).toList()
          : const [],
    );
  }

  static WorshipScheduledPerson person(Map<String, dynamic> a) =>
      WorshipScheduledPerson(
        id: organizeInt(a['id']),
        memberId: organizeInt(a['member_id']),
        fullName: '${a['full_name'] ?? ''}',
        positionId: organizeInt(a['worship_position_id']),
        positionName: '${a['position_name'] ?? ''}',
        leadsWorship: a['leads_worship'] == true,
        teamId: organizeIntOrNull(a['worship_team_id']),
        status: '${a['status'] ?? 'pending'}',
      );

  static WorshipPlanSource source(Map<String, dynamic> json) =>
      WorshipPlanSource(
        isEvent: json['type'] == 'event',
        eventId: organizeIntOrNull(json['event_id']),
        serviceId: organizeIntOrNull(json['service_id']),
        date: '${json['date']}',
        title: '${json['title'] ?? ''}',
        startsAt: parseWorshipDateTime('${json['starts_at']}'),
      );
}
