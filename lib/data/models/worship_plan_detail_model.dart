import '../../core/utils/worship_date_format.dart';
import '../../domain/entities/worship_plan_assignment.dart';
import '../../domain/entities/worship_plan_detail.dart';
import '../../domain/entities/worship_setlist_item.dart';
import '../../domain/entities/worship_song_option.dart';

int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
String? _str(Object? v) => v is String && v.isNotEmpty ? v : null;

Map<String, dynamic> _attrs(Map<String, dynamic> json) =>
    json['attributes'] is Map<String, dynamic>
    ? json['attributes'] as Map<String, dynamic>
    : json;

List<Map<String, dynamic>> _maps(Object? v) =>
    v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];

WorshipPlanAssignment assignmentFromJson(Map<String, dynamic> a) =>
    WorshipPlanAssignment(
      id: _int(a['id']) ?? 0,
      memberId: _int(a['member_id']) ?? 0,
      fullName: _str(a['full_name']) ?? '',
      positionName: _str(a['position_name']) ?? '',
      leadsWorship: a['leads_worship'] == true,
      status: _str(a['status']) ?? 'pending',
      declineReason: _str(a['decline_reason']),
      groupName: _str(a['group_name']),
    );

WorshipSetlistItem setlistItemFromJson(Map<String, dynamic> i) =>
    WorshipSetlistItem(
      id: _int(i['id']),
      isSong: i['type'] == 'song',
      title: _str(i['title']) ?? '',
      description: _str(i['description']),
      songId: _int(i['song_id']),
      artist: _str(i['artist']),
      key: _str(i['key']),
      durationMinutes: _int(i['duration_minutes']),
      leadMemberId: _int(i['lead_member_id']),
      leadName: _str(i['lead_name']),
      keyOverridden: i['key_overridden'] == true,
      tempo: _int(i['tempo']),
      timeSignature: _str(i['time_signature']),
    );

WorshipPlanDetail planDetailFromJson(Map<String, dynamic> response) {
  final data = response['data'] is Map<String, dynamic>
      ? response['data'] as Map<String, dynamic>
      : response;
  final a = _attrs(data);
  final ends = _str(a['ends_at']);
  return WorshipPlanDetail(
    id: _int(data['id']) ?? 0,
    title: _str(a['title']) ?? '',
    startsAt: parseWorshipDateTime('${a['starts_at']}'),
    endsAt: ends == null ? null : parseWorshipDateTime(ends),
    isPublished: a['status'] == 'published',
    notes: _str(a['notes']),
    assignments: _maps(a['assignments']).map(assignmentFromJson).toList(),
    setlist: _maps(a['setlist']).map(setlistItemFromJson).toList(),
    canEditSetlist: a['can_edit_setlist'] == true,
  );
}

List<WorshipSongOption> songOptionsFromJson(Map<String, dynamic> response) =>
    _maps(response['data']).map((s) {
      final a = _attrs(s);
      return WorshipSongOption(
        id: _int(s['id']) ?? 0,
        title: _str(a['title']) ?? '',
        artist: _str(a['artist']),
        defaultKey: _str(a['default_key']),
      );
    }).toList();
