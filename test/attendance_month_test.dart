import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/attendance.dart';
import 'package:iumec/domain/entities/attendance_month.dart';
import 'package:iumec/domain/entities/church_service.dart';

ChurchService _service(String id, int day, String time) =>
    ChurchService(id: id, name: 'Culto', startTime: time, endTime: '', day: day);

Attendance _attendance(int id, DateTime date, {bool event = false}) => Attendance(
      id: id,
      memberId: 1,
      date: date,
      serviceId: event ? null : 1,
      eventId: event ? 9 : null,
    );

void main() {
  // Guachené: Tuesday 18:00, Thursday 17:30, Sunday 09:00.
  final services = [_service('tue', 2, '18:00:00'), _service('thu', 4, '17:30:00'), _service('sun', 7, '09:00:00')];
  // Tuesday 15 December 2026, 10:00.
  final now = DateTime(2026, 12, 15, 10);

  test('December 2026 starts on Tuesday and has 31 days', () {
    final m = AttendanceMonth.build(attendances: const [], services: const [], month: now, now: now);
    expect(m.leadingBlanks, 1);
    expect(m.daysInMonth, 31);
  });

  test('counts services already held and the ones attended', () {
    final m = AttendanceMonth.build(
      attendances: [
        _attendance(1, DateTime(2026, 12, 13, 9, 20)),
        _attendance(2, DateTime(2026, 12, 13, 19), event: true),
        _attendance(3, DateTime(2026, 11, 26, 18)),
      ],
      services: services,
      month: now,
      now: now,
    );
    // 1, 3, 6, 8, 10, 13 already happened; today's (15th, 18:00) not yet.
    expect(m.servicesHeld, 6);
    expect(m.servicesAttended, 1);
    expect(m.byDay.keys, [13]);
    expect(m.byDay[13]!.length, 2);
    expect(m.servicesByDay.containsKey(15), isTrue);
    expect(m.servicesByDay.containsKey(14), isFalse);
  });

  test('a future month has scheduled services but none held', () {
    final m = AttendanceMonth.build(
      attendances: const [],
      services: services,
      month: DateTime(2027, 1),
      now: now,
    );
    expect(m.servicesHeld, 0);
    expect(m.servicesByDay, isNotEmpty);
  });
}
