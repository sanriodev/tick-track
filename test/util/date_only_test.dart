import 'package:flutter_test/flutter_test.dart';
import 'package:ticktrack/util/date_only.dart';

void main() {
  group('toIsoDate', () {
    test('pads month and day', () {
      expect(toIsoDate(DateTime(2026, 3, 7)), '2026-03-07');
    });
  });

  group('parseIsoDate', () {
    test('parses a plain date as local midnight', () {
      expect(parseIsoDate('2026-12-24'), DateTime(2026, 12, 24));
    });

    test('ignores a time part', () {
      expect(parseIsoDate('2026-12-24T23:00:00.000Z'), DateTime(2026, 12, 24));
    });

    test('returns null for missing or malformed values', () {
      expect(parseIsoDate(null), isNull);
      expect(parseIsoDate('2026-1'), isNull);
      expect(parseIsoDate('abcd-ef-gh'), isNull);
    });
  });

  group('daysFromToday', () {
    test('is zero for today and counts whole days', () {
      final DateTime now = today();
      expect(daysFromToday(now), 0);
      expect(daysFromToday(now.add(const Duration(days: 1, hours: 2))), 1);
      expect(daysFromToday(DateTime(now.year, now.month, now.day - 3)), -3);
    });

    test('counts calendar days across a whole year', () {
      final DateTime now = today();
      final DateTime inAYear = DateTime(now.year + 1, now.month, now.day);
      final int expected = DateTime.utc(now.year + 1, now.month, now.day)
          .difference(DateTime.utc(now.year, now.month, now.day))
          .inDays;
      expect(daysFromToday(inAYear), expected);
    });
  });
}
