String toIsoDate(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime? parseIsoDate(dynamic json) {
  if (json is! String || json.length < 10) {
    return null;
  }
  final List<int?> parts =
      json.substring(0, 10).split('-').map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) {
    return null;
  }
  return DateTime(parts[0]!, parts[1]!, parts[2]!);
}

DateTime today() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

int daysFromToday(DateTime date) {
  final DateTime now = today();
  final DateTime dateUtc = DateTime.utc(date.year, date.month, date.day);
  final DateTime todayUtc = DateTime.utc(now.year, now.month, now.day);
  return dateUtc.difference(todayUtc).inDays;
}
