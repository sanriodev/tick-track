import 'package:flutter_test/flutter_test.dart';
import 'package:ticktrack/util/money.dart';

void main() {
  group('parseAmountToCents', () {
    test('accepts comma and dot as decimal separator', () {
      expect(parseAmountToCents('12,34'), 1234);
      expect(parseAmountToCents('12.34'), 1234);
      expect(parseAmountToCents(' 7 '), 700);
    });

    test('rounds to whole cents', () {
      expect(parseAmountToCents('0,105'), 11);
      expect(parseAmountToCents('19,99'), 1999);
    });

    test('rejects empty, zero, negative and invalid input', () {
      expect(parseAmountToCents(''), isNull);
      expect(parseAmountToCents('0'), isNull);
      expect(parseAmountToCents('-5'), isNull);
      expect(parseAmountToCents('1,2,3'), isNull);
    });
  });

  test('centsToInput always shows two decimals', () {
    expect(centsToInput(1250), '12.50');
    expect(centsToInput(5), '0.05');
  });

  test('formatCents uses the locale decimal separator', () {
    expect(formatCents(123456, 'EUR', 'de'), contains('1.234,56'));
    expect(formatCents(123456, 'EUR', 'en'), contains('1,234.56'));
  });
}
