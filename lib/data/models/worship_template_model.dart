import '../../domain/entities/worship_reminder_rule.dart';
import '../../domain/entities/worship_template.dart';
import '../../domain/entities/worship_template_plan_result.dart';
import 'worship_organize_json.dart';

/// Readers and writers of the template, reminder rule and plan-from-template JSON.
abstract final class WorshipTemplateModel {
  static List<Map<String, dynamic>> _list(dynamic v) =>
      v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];

  static String? _text(dynamic v) {
    final s = v == null ? '' : '$v'.trim();
    return s.isEmpty ? null : s;
  }

  static WorshipTemplate fromJson(Map<String, dynamic> json) {
    final a = organizeAttrs(json);
    return WorshipTemplate(
      id: organizeInt(json['id']),
      name: '${a['name'] ?? ''}',
      planTitle: _text(a['plan_title']),
      notes: _text(a['notes']),
      moments: [
        for (final m in _list(a['moments']))
          WorshipTemplateMoment(
            title: '${m['title'] ?? ''}',
            description: _text(m['description']),
            durationMinutes: organizeIntOrNull(m['duration_minutes']),
          ),
      ],
      slots: [
        for (final s in _list(a['slots']))
          WorshipTemplateSlot(
            positionId: organizeInt(s['worship_position_id']),
            positionName: '${s['position_name'] ?? ''}',
            memberId: organizeIntOrNull(s['member_id']),
            fullName: _text(s['full_name']),
            teamId: organizeIntOrNull(s['worship_team_id']),
          ),
      ],
    );
  }

  /// Body of the create and update requests.
  static Map<String, dynamic> toBody(WorshipTemplate t) => {
    'name': t.name,
    'plan_title': t.planTitle,
    'notes': t.notes,
    'moments': [
      for (final m in t.moments)
        {
          'title': m.title,
          'description': m.description,
          'duration_minutes': m.durationMinutes,
        },
    ],
    'slots': [
      for (final s in t.slots)
        {
          'worship_position_id': s.positionId,
          'member_id': s.memberId,
          'worship_team_id': s.teamId,
        },
    ],
  };

  static WorshipReminderRule rule(Map<String, dynamic> json) {
    final a = organizeAttrs(json);
    final parts = '${a['time'] ?? '0:0'}'.split(':');
    return WorshipReminderRule(
      id: organizeInt(json['id']),
      templateId: organizeIntOrNull(a['worship_template_id']),
      daysBefore: organizeInt(a['days_before']),
      hour: int.tryParse(parts.first) ?? 0,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
      audience: WorshipReminderAudience.fromValue('${a['audience']}'),
    );
  }

  static Map<String, dynamic> ruleBody(WorshipReminderRule r) => {
    'worship_template_id': r.templateId,
    'days_before': r.daysBefore,
    'time': r.apiTime,
    'audience': r.audience.name,
  };

  static List<WorshipTemplateIssue> _issues(dynamic v) => [
    for (final i in _list(v))
      WorshipTemplateIssue(
        memberId: organizeIntOrNull(i['member_id']),
        fullName: _text(i['full_name']),
        positionName: _text(i['position_name']),
        reason:
            _text(i['reason']) ??
            (_list(i['conflicts']).isEmpty
                ? null
                : _text(_list(i['conflicts']).first['type'])),
      ),
  ];

  static WorshipTemplatePlanResult planResult(Map<String, dynamic> body) {
    final data = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    final meta = body['meta'] is Map<String, dynamic>
        ? body['meta'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return WorshipTemplatePlanResult(
      planId: organizeInt(data['id']),
      scheduledCount: _list(organizeAttrs(data)['assignments']).length,
      skipped: _issues(meta['skipped']),
      warnings: _issues(meta['warnings']),
      openPositions: _issues(meta['open_positions']),
    );
  }
}
