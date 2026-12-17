import 'package:hive/hive.dart';

class ShoppingHistoryStore {
  static final ShoppingHistoryStore _instance =
      ShoppingHistoryStore._privateConstructor();
  factory ShoppingHistoryStore() => _instance;
  ShoppingHistoryStore._privateConstructor();

  static const String boxName = 'shoppingHistory';
  static const int _maxEntriesPerList = 60;

  Box get _box => Hive.box(boxName);

  static Future<void> openBox() async {
    await Hive.openBox(boxName);
  }

  Map<String, String?> _entriesOf(int taskListId) {
    final dynamic stored = _box.get(taskListId.toString());
    if (stored is! Map) {
      return {};
    }
    return stored.map(
      (dynamic key, dynamic value) => MapEntry(key as String, value as String?),
    );
  }

  List<String> titlesOf(int taskListId) {
    return _entriesOf(taskListId).keys.toList().reversed.toList();
  }

  String? categoryFor(int taskListId, String title) {
    final String normalized = title.trim().toLowerCase();
    for (final MapEntry<String, String?> entry
        in _entriesOf(taskListId).entries) {
      if (entry.key.toLowerCase() == normalized) {
        return entry.value;
      }
    }
    return null;
  }

  Future<void> remember(int taskListId, String title, String? category) async {
    final Map<String, String?> entries = _entriesOf(taskListId);
    entries.removeWhere(
      (String key, _) => key.toLowerCase() == title.trim().toLowerCase(),
    );
    entries[title.trim()] = category;
    final List<String> keys = entries.keys.toList();
    final int overflow = keys.length - _maxEntriesPerList;
    for (int index = 0; index < overflow; index++) {
      entries.remove(keys[index]);
    }
    await _box.put(taskListId.toString(), entries);
  }
}
