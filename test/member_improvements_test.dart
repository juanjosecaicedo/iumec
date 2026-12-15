import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/attendance_summary_model.dart';
import 'package:iumec/data/models/member_birthday_model.dart';
import 'package:iumec/data/models/spiritual_profile_model.dart';
import 'package:iumec/data/sources/remote/appointment_remote_data_source.dart';
import 'package:iumec/data/sources/remote/attendance_remote_data_source.dart';
import 'package:iumec/data/sources/remote/member_community_remote_data_source.dart';
import 'package:iumec/services/event_api_service.dart';

void main() {
  test('AppointmentRemoteDataSource.rescheduleAppointment sends PATCH', () async {
    late http.Request captured;
    final client = MockClient((req) async {
      captured = req;
      return http.Response(
        jsonEncode({
          'data': {
            'id': '5',
            'attributes': {
              'type': 'pastoral',
              'type_label': 'Pastoral',
              'status': 'pending',
              'status_label': 'Pendiente',
              'scheduled_at': '2026-12-01 10:00:00',
            },
          },
        }),
        200,
      );
    });

    final ds = AppointmentRemoteDataSource(client);
    final updated = await ds.rescheduleAppointment(
      id: 5,
      memberId: 10,
      scheduledAt: DateTime(2026, 12, 1, 10, 0),
    );
    expect(captured.method, 'PATCH');
    expect(captured.url.path, '/api/v1/public/member/appointments/5/reschedule');
    expect(updated.id, 5);
  });

  test('AttendanceSummaryModel and getAttendanceSummary parse correctly', () async {
    final client = MockClient((req) async {
      expect(req.url.path, '/api/v1/public/member/attendances/summary');
      return http.Response(
        jsonEncode({
          'data': {
            'member_id': 7,
            'total_attendances': 14,
            'total_events': 4,
            'total_services': 10,
            'last_attendance_date': '2026-11-15',
            'streak_weeks': 3,
          },
        }),
        200,
      );
    });

    final ds = AttendanceRemoteDataSource(client);
    final summary = await ds.getAttendanceSummary(memberId: 7);
    expect(summary, isA<AttendanceSummaryModel>());
    expect(summary.totalAttendances, 14);
    expect(summary.streakWeeks, 3);
    expect(summary.totalServices, 10);
  });

  test('EventApiService.cancelEventRegistration sends DELETE', () async {
    late http.Request captured;
    final client = MockClient((req) async {
      captured = req;
      return http.Response(
        jsonEncode({
          'data': {
            'id': '22',
            'attributes': {
              'event_id': 3,
              'church_id': 1,
              'member_id': 7,
              'registrant_name': 'Ana',
              'registrant_email': 'ana@test.com',
              'registrant_phone': '3001234567',
              'document_number': '123456',
              'registration_code': 'REG-22',
              'status': 'cancelled',
              'payment_status': 'unpaid',
              'total_price': 0,
              'amount_paid': 0,
              'registered_at': '2026-11-10T10:00:00Z',
            },
          },
        }),
        200,
      );
    });

    final svc = EventApiService(client);
    final reg = await svc.cancelEventRegistration(
      registrationId: 22,
      documentNumber: '123456',
    );
    expect(captured.method, 'DELETE');
    expect(captured.url.path,
        '/api/v1/public/member/event-registrations/22/cancel');
    expect(reg.status, 'cancelled');
  });

  test('MemberCommunityRemoteDataSource parses spiritual profile and birthdays',
      () async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/spiritual-profile')) {
        return http.Response(
          jsonEncode({
            'data': {
              'member_id': 7,
              'score': 85,
              'daily_challenge': {'accuracy': 80, 'answers': 12},
              'breakdown': {'baptism': 30, 'teams': 25},
              'milestones': {
                'made_decision': true,
                'baptized': true,
                'is_pastor': false,
                'teams_count': 2,
                'teams': ['Alabanza', 'Jóvenes'],
              },
            },
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 3,
              'first_name': 'Carlos',
              'last_name': 'Gómez',
              'full_name': 'Carlos Gómez',
              'birth_month': 11,
              'birth_day': 20,
              'birth_date': '11-20',
              'color': '#2A6C00',
            },
          ],
        }),
        200,
      );
    });

    final ds = MemberCommunityRemoteDataSource(client);
    final profile = await ds.getSpiritualProfile(memberId: 7);
    final birthdays = await ds.getBirthdays(memberId: 7);

    expect(profile, isA<SpiritualProfileModel>());
    expect(profile.score, 85);
    expect(profile.milestones.baptized, isTrue);
    expect(profile.milestones.teamsCount, 2);
    expect(profile.challengeAccuracy, 80);

    expect(birthdays.single, isA<MemberBirthdayModel>());
    expect(birthdays.single.fullName, 'Carlos Gómez');
    expect(birthdays.single.birthDate, '11-20');
  });
}
