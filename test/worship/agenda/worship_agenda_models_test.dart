import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/worship_assignment_model.dart';
import 'package:iumec/data/models/worship_unavailability_model.dart';
import 'package:iumec/domain/entities/worship_assignment.dart';

void main() {
  test('assignment parses the JSON:API resource', () {
    final m = WorshipAssignmentModel.fromJson({
      'id': '12',
      'type': 'worship_assignments',
      'attributes': {
        'worship_plan_id': 7,
        'member_id': 3,
        'full_name': 'Ana Gómez',
        'position_name': 'Voz principal',
        'leads_worship': true,
        'status': 'declined',
        'responded_at': '2026-12-01 09:00:00',
        'decline_reason': 'Viaje: fuera',
        'plan': {
          'id': 7,
          'title': 'Culto dominical',
          'starts_at': '2026-12-06 10:00:00',
          'status': 'published',
          'published_by': 'Pablo Ríos',
          'songs_count': 4,
        },
      },
    });
    expect(m.id, 12);
    expect(m.planId, 7);
    expect(m.planTitle, 'Culto dominical');
    expect(m.planStartsAt, DateTime(2026, 12, 6, 10));
    expect(m.status, WorshipAssignmentStatus.declined);
    expect(m.declineReason, 'Viaje: fuera');
    expect(m.leadsWorship, isTrue);
    expect(m.publishedBy, 'Pablo Ríos');
    expect(m.songsCount, 4);
  });

  test('unavailability counts both end days', () {
    final m = WorshipUnavailabilityModel.fromJson({
      'id': '4',
      'type': 'worship_unavailabilities',
      'attributes': {
        'member_id': 3,
        'starts_at': '2026-12-20 00:00:00',
        'ends_at': '2026-12-27 23:59:59',
        'reason': 'Vacaciones',
      },
    });
    expect(m.id, 4);
    expect(m.days, 8);
    expect(m.coversDay(DateTime(2026, 12, 27)), isTrue);
    expect(m.coversDay(DateTime(2026, 12, 28)), isFalse);
  });
}
