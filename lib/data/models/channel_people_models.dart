import '../../domain/entities/channel_people.dart';

class ChannelPeopleModel {
  static ChannelPeople fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final d = data is Map<String, dynamic> ? data : json;
    return ChannelPeople(
      leaders: list(d['leaders']),
      members: list(d['members']),
      readers: list(d['readers']),
      canManage: d['can_manage'] == true,
    );
  }

  static TeamCandidatesPage page(Map<String, dynamic> json) {
    final meta = json['meta'];
    final current = meta is Map ? _int(meta['current_page']) : 1;
    final last = meta is Map ? _int(meta['last_page']) : 1;
    return TeamCandidatesPage(list(json['data']), hasMore: current < last);
  }

  static List<ChannelPerson> list(Object? raw) => [
    if (raw is List)
      for (final e in raw.whereType<Map<String, dynamic>>())
        ChannelPerson(
          type: '${e['type']}',
          id: _int(e['id']),
          name: '${e['name'] ?? ''}',
          inTeam: e['in_team'] == true,
          churchName: e['church_name'] is String ? e['church_name'] as String : null,
          avatarUrl: e['avatar'] is String ? e['avatar'] as String : null,
        ),
  ];

  static int _int(Object? raw) =>
      raw is num ? raw.toInt() : int.tryParse('$raw') ?? 0;
}
