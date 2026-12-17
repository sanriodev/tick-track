import 'package:hive/hive.dart';

class PendingJoinStore {
  static final PendingJoinStore _instance = PendingJoinStore._privateConstructor();
  factory PendingJoinStore() => _instance;
  PendingJoinStore._privateConstructor();

  static const String _key = 'pendingJoinCode';

  Box get _box => Hive.box('groupContext');

  String? get code => _box.get(_key) as String?;

  Future<void> remember(String joinCode) async {
    await _box.put(_key, normalizeJoinCode(joinCode));
  }

  Future<void> clear() async {
    await _box.delete(_key);
  }
}

String normalizeJoinCode(String raw) {
  return raw.trim().toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
}

const String inviteBaseUrl = 'https://tick-track.app/join/';

String inviteLinkFor(String joinCode) => '$inviteBaseUrl$joinCode';
