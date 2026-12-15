import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/church.dart';
import 'package:iumec/domain/entities/church_directory_entry.dart';
import 'package:iumec/domain/entities/church_service.dart';
import 'package:iumec/domain/entities/geo_point.dart';
import 'package:iumec/domain/entities/next_church_service.dart';

ChurchService _service(String id, int day, String time) =>
    ChurchService(id: id, name: 'Culto', startTime: time, endTime: '', day: day);

void main() {
  // Monday 14 December 2026, 20:00.
  final monday8pm = DateTime(2026, 12, 14, 20);

  group('NextChurchService.find', () {
    test('picks tomorrow over later days', () {
      final next = NextChurchService.find([
        _service('sun', 7, '09:00:00'),
        _service('tue', 2, '18:00:00'),
        _service('thu', 4, '17:30:00'),
      ], monday8pm)!;
      expect(next.service.id, 'tue');
      expect(next.isTomorrow, isTrue);
      expect(next.startsAt, DateTime(2026, 12, 15, 18));
    });

    test('a service later today is today; one already past moves a week', () {
      final later = NextChurchService.find([_service('mon', 1, '21:00')], monday8pm)!;
      expect(later.isToday, isTrue);
      final past = NextChurchService.find([_service('mon', 1, '07:00')], monday8pm)!;
      expect(past.daysAhead, 7);
    });

    test('no services gives null', () {
      expect(NextChurchService.find(const [], monday8pm), isNull);
    });
  });

  group('GeoPoint', () {
    test('parses valid text and rejects empty, zero or out of range', () {
      expect(GeoPoint.tryParse('3.45', '-76.53'), isNotNull);
      expect(GeoPoint.tryParse('', '-76.53'), isNull);
      expect(GeoPoint.tryParse('0', '0'), isNull);
      expect(GeoPoint.tryParse('95', '10'), isNull);
    });

    test('measures Cali to Bogotá at about 300 km', () {
      final cali = const GeoPoint(3.4516, -76.5320);
      final bogota = const GeoPoint(4.7110, -74.0721);
      expect(cali.distanceKmTo(bogota), closeTo(300, 15));
    });
  });

  group('ChurchDirectoryEntry.build', () {
    final near = Church(id: '1', name: 'Cerca', latitude: '3.45', longitude: '-76.53',
        services: [_service('a', 1, '21:00')]);
    final far = Church(id: '2', name: 'Lejos', latitude: '4.71', longitude: '-74.07');
    final noPoint = Church(id: '3', name: 'Sin punto');

    test('sorts by distance with churches without a point last', () {
      final list = ChurchDirectoryEntry.build(
        churches: [noPoint, far, near],
        filter: ChurchesFilter.all,
        now: monday8pm,
        from: const GeoPoint(3.44, -76.52),
      );
      expect(list.map((e) => e.church.id), ['1', '2', '3']);
      expect(list.last.distanceKm, isNull);
    });

    test('keeps API order without a location, and filters today', () {
      final all = ChurchDirectoryEntry.build(
          churches: [far, near], filter: ChurchesFilter.all, now: monday8pm);
      expect(all.map((e) => e.church.id), ['2', '1']);
      final today = ChurchDirectoryEntry.build(
          churches: [far, near, noPoint], filter: ChurchesFilter.today, now: monday8pm);
      expect(today.map((e) => e.church.id), ['1']);
    });
  });
}
