import '../../domain/entities/worship_group.dart';
import '../../domain/entities/worship_organizer.dart';
import '../../domain/entities/worship_position.dart';
import 'worship_organize_json.dart';

abstract final class WorshipSetupModel {
  static String? _text(dynamic v) {
    final t = v is String ? v.trim() : '';
    return t.isEmpty ? null : t;
  }

  static WorshipPosition position(Map<String, dynamic> json) {
    final a = organizeAttrs(json);
    return WorshipPosition(
      id: organizeInt(json['id']),
      name: '${a['name'] ?? ''}',
      leadsWorship: a['leads_worship'] == true,
      groupName: _text(a['group_name']),
      sortOrder: organizeInt(a['sort_order']),
    );
  }

  static WorshipGroup group(Map<String, dynamic> json) {
    final a = organizeAttrs(json);
    final members = a['members'];
    return WorshipGroup(
      id: organizeInt(json['id']),
      teamId: organizeInt(a['team_id']),
      name: '${a['name'] ?? ''}',
      members: members is List
          ? members
                .whereType<Map<String, dynamic>>()
                .map(
                  (m) => WorshipGroupMember(
                    memberId: organizeInt(m['member_id']),
                    fullName: '${m['full_name'] ?? ''}',
                    isLeader: m['is_leader'] == true,
                  ),
                )
                .toList()
          : const [],
    );
  }

  static WorshipAvailableTeam availableTeam(Map<String, dynamic> json) =>
      WorshipAvailableTeam(
        id: organizeInt(json['id']),
        name: '${json['name'] ?? ''}',
      );

  static WorshipOrganizer? organizer(Map<String, dynamic> json) {
    final a = organizeAttrs(json);
    final role = WorshipOrganizerRole.fromValue('${a['role']}');
    if (role == null) return null;
    return WorshipOrganizer(
      id: organizeInt(json['id']),
      memberId: organizeInt(a['member_id']),
      fullName: '${a['full_name'] ?? ''}',
      role: role,
    );
  }
}
