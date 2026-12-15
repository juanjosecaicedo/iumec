import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/birthday_utils.dart';

void main() {
  final today = DateTime(2026, 12, 15, 10);

  test('detects the birthday whatever the birth year or time', () {
    expect(isBirthdayOn('1990-12-15', today), isTrue);
    expect(isBirthdayOn('1990-12-15T00:00:00.000000Z', today), isTrue);
    expect(isBirthdayOn('1990-12-16', today), isFalse);
    expect(isBirthdayOn(null, today), isFalse);
    expect(isBirthdayOn('', today), isFalse);
  });

  test('29 February is celebrated on the 28th in common years', () {
    expect(isSameBirthday(2, 29, DateTime(2027, 2, 28)), isTrue);
    expect(isSameBirthday(2, 29, DateTime(2028, 2, 28)), isFalse);
    expect(isSameBirthday(2, 29, DateTime(2028, 2, 29)), isTrue);
  });

  test('next birthday is today, later this year, or next year', () {
    expect(nextBirthday(12, 15, today), DateTime(2026, 12, 15));
    expect(nextBirthday(12, 20, today), DateTime(2026, 12, 20));
    expect(nextBirthday(1, 3, today), DateTime(2027, 1, 3));
  });

  test('day key is zero padded', () {
    expect(dayKey(DateTime(2026, 3, 7)), '2026-03-07');
  });
}
