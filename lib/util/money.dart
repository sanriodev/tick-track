import 'package:intl/intl.dart';

String formatCents(int cents, String currency, String locale) {
  final NumberFormat format = NumberFormat.simpleCurrency(
    locale: locale,
    name: currency,
  );
  return format.format(cents / 100);
}

int? parseAmountToCents(String input) {
  final String normalized = input.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (normalized.isEmpty) {
    return null;
  }
  final double? amount = double.tryParse(normalized);
  if (amount == null || amount <= 0) {
    return null;
  }
  return (amount * 100).round();
}

String centsToInput(int cents) {
  return (cents / 100).toStringAsFixed(2);
}
