import '../../domain/entities/small_group.dart';

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  final s = v.toString();
  return int.tryParse(s) ?? double.tryParse(s)?.round();
}

String? _toStr(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  return null;
}

bool _toBool(dynamic v, [bool fallback = false]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final lower = v.toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return fallback;
}

List<dynamic> _toList(dynamic v) {
  if (v is List<dynamic>) return v;
  if (v is Map<String, dynamic> && v['data'] is List<dynamic>) {
    return v['data'] as List<dynamic>;
  }
  return const <dynamic>[];
}

class SmallGroupMemberItemModel extends SmallGroupMemberItem {
  const SmallGroupMemberItemModel({
    required super.id,
    required super.memberId,
    required super.fullName,
    required super.role,
    required super.status,
  });

  factory SmallGroupMemberItemModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final member = attrs['member'] is Map<String, dynamic>
        ? attrs['member'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final fullName = _toStr(member['full_name']) ??
        _toStr(attrs['full_name']) ??
        '${_toStr(member['first_name']) ?? ''} ${_toStr(member['last_name']) ?? ''}'
            .trim();
    return SmallGroupMemberItemModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      memberId: _toInt(attrs['member_id'] ?? member['id']) ?? 0,
      fullName: fullName.isEmpty ? 'Miembro' : fullName,
      role: _toStr(attrs['role']) ?? 'member',
      status: _toStr(attrs['status']) ?? 'active',
    );
  }
}

class SmallGroupSessionItemModel extends SmallGroupSessionItem {
  const SmallGroupSessionItemModel({
    required super.id,
    required super.date,
    required super.topic,
    super.notes,
    super.visitorsCount,
  });

  factory SmallGroupSessionItemModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return SmallGroupSessionItemModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      date: _toStr(attrs['date']) ?? '',
      topic: _toStr(attrs['topic']) ?? '',
      notes: _toStr(attrs['notes']),
      visitorsCount: _toInt(attrs['visitors_count']) ?? 0,
    );
  }
}

class SmallGroupModel extends SmallGroup {
  const SmallGroupModel({
    required super.id,
    required super.churchId,
    required super.name,
    super.description,
    super.category,
    super.meetingDay,
    super.meetingTime,
    super.address,
    super.capacity,
    super.isOpen,
    super.status,
    super.membersCount,
    super.myMembershipStatus,
    super.myRole,
    super.isLeader,
    super.leaderName,
    super.members,
    super.recentSessions,
  });

  factory SmallGroupModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final leader = attrs['leader_member'] is Map<String, dynamic>
        ? attrs['leader_member'] as Map<String, dynamic>
        : null;
    final rawMembers = _toList(attrs['members']);
    final rawSessions = _toList(attrs['recent_sessions']);

    return SmallGroupModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      churchId: _toInt(attrs['church_id']) ?? 0,
      name: _toStr(attrs['name']) ?? '',
      description: _toStr(attrs['description']),
      category: _toStr(attrs['category']),
      meetingDay: _toStr(attrs['meeting_day']),
      meetingTime: _toStr(attrs['meeting_time']),
      address: _toStr(attrs['address']),
      capacity: _toInt(attrs['capacity']),
      isOpen: _toBool(attrs['is_open'], true),
      status: _toStr(attrs['status']) ?? 'active',
      membersCount: _toInt(attrs['members_count']) ?? 0,
      myMembershipStatus: _toStr(attrs['my_membership_status']),
      myRole: _toStr(attrs['my_role']),
      isLeader: _toBool(attrs['is_leader'], false),
      leaderName: _toStr(leader?['full_name']),
      members: rawMembers
          .whereType<Map<String, dynamic>>()
          .map(SmallGroupMemberItemModel.fromJson)
          .toList(),
      recentSessions: rawSessions
          .whereType<Map<String, dynamic>>()
          .map(SmallGroupSessionItemModel.fromJson)
          .toList(),
    );
  }
}

class SmallGroupPageModel extends SmallGroupPage {
  const SmallGroupPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory SmallGroupPageModel.fromJson(Map<String, dynamic> json) {
    final rawList = _toList(json['data']);
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(SmallGroupModel.fromJson)
        .toList();
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : null;
    return SmallGroupPageModel(
      items: items,
      currentPage: _toInt(meta?['current_page']) ?? 1,
      lastPage: _toInt(meta?['last_page']) ?? 1,
      total: _toInt(meta?['total']) ?? items.length,
    );
  }
}
