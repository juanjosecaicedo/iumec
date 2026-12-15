import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/calendar_link.dart';

void main() {
  test('builds a Google Calendar link with UTC start and end', () {
    final link = Uri.parse(googleCalendarLink(
      title: 'Consejería',
      start: DateTime.utc(2026, 7, 17, 17),
      location: 'Oficina pastoral',
    ));
    expect(link.host, 'calendar.google.com');
    expect(link.queryParameters['action'], 'TEMPLATE');
    expect(link.queryParameters['text'], 'Consejería');
    expect(link.queryParameters['dates'], '20260717T170000Z/20260717T180000Z');
    expect(link.queryParameters['location'], 'Oficina pastoral');
    expect(link.queryParameters.containsKey('details'), isFalse);
  });
}
