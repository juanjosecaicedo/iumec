import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/worship_template_model.dart';
import 'package:iumec/domain/entities/worship_reminder_rule.dart';
import 'package:iumec/domain/entities/worship_template.dart';

void main() {
  test('template resource is read with moments, slots and ids as strings', () {
    final t = WorshipTemplateModel.fromJson({
      'id': '4',
      'type': 'worship_templates',
      'attributes': {
        'church_id': 1,
        'name': 'Culto dominical',
        'plan_title': 'Culto de adoración',
        'notes': null,
        'moments': [
          {
            'id': 1,
            'position': 1,
            'title': 'Oración inicial',
            'description': 'Todos de pie',
            'duration_minutes': 5,
          },
          {'id': 2, 'position': 2, 'title': 'Mensaje', 'description': null},
        ],
        'slots': [
          {
            'id': 3,
            'worship_position_id': 2,
            'position_name': 'Voz',
            'member_id': 25,
            'full_name': 'Lucía Pardo',
            'worship_team_id': 3,
          },
          {'id': 4, 'worship_position_id': 5, 'position_name': 'Batería'},
        ],
        'reminder_rules': [],
      },
    });
    expect(t.id, 4);
    expect(t.planTitle, 'Culto de adoración');
    expect(t.notes, isNull);
    expect(t.moments.map((m) => m.title), ['Oración inicial', 'Mensaje']);
    expect(t.moments.first.durationMinutes, 5);
    expect(t.moments.last.durationMinutes, isNull);
    expect(t.slots.first.fullName, 'Lucía Pardo');
    expect(t.slots.first.teamId, 3);
    expect(t.slots.last.memberId, isNull);
  });

  test('template body replaces moments and slots in order', () {
    final body = WorshipTemplateModel.toBody(
      const WorshipTemplate(
        id: 0,
        name: 'A',
        moments: [WorshipTemplateMoment(title: 'M', durationMinutes: 3)],
        slots: [WorshipTemplateSlot(positionId: 2, memberId: 5, teamId: 3)],
      ),
    );
    expect(body['name'], 'A');
    expect((body['moments'] as List).single['duration_minutes'], 3);
    expect((body['slots'] as List).single, {
      'worship_position_id': 2,
      'member_id': 5,
      'worship_team_id': 3,
    });
  });

  test('reminder rule reads H:i and H:i:s times and writes H:i', () {
    final a = WorshipTemplateModel.rule({
      'id': '2',
      'attributes': {
        'worship_template_id': 4,
        'days_before': 2,
        'time': '18:05:00',
        'audience': 'everyone',
      },
    });
    expect((a.hour, a.minute), (18, 5));
    expect(a.audience, WorshipReminderAudience.everyone);
    expect(a.templateId, 4);
    final b = WorshipTemplateModel.rule({
      'id': '3',
      'attributes': {'days_before': 0, 'time': '07:00', 'audience': 'pending'},
    });
    expect(b.templateId, isNull);
    expect(WorshipTemplateModel.ruleBody(b)['time'], '07:00');
    expect(WorshipTemplateModel.ruleBody(b)['audience'], 'pending');
  });

  test('plan result counts people and reads skipped, warnings and open slots', () {
    final r = WorshipTemplateModel.planResult({
      'data': {
        'id': '12',
        'attributes': {
          'assignments': [
            {'id': 1},
            {'id': 2},
          ],
        },
      },
      'meta': {
        'skipped': [
          {
            'member_id': 8,
            'full_name': 'Ana Gil',
            'worship_position_id': 2,
            'position_name': 'Voz',
            'reason': 'No pertenece a un grupo.',
          },
        ],
        'warnings': [
          {
            'member_id': 9,
            'full_name': 'Luis',
            'position_name': 'Batería',
            'conflicts': [
              {'type': 'unavailable'},
            ],
          },
        ],
        'open_positions': [
          {'worship_position_id': 4, 'position_name': 'Teclado'},
        ],
      },
    });
    expect(r.planId, 12);
    expect(r.scheduledCount, 2);
    expect(r.skipped.single.reason, 'No pertenece a un grupo.');
    expect(r.warnings.single.reason, 'unavailable');
    expect(r.openPositions.single.positionName, 'Teclado');
  });
}
