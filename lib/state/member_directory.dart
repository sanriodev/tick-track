import 'package:ticktrack/backend/service/backend_service.dart';
import 'package:ticktrack/models/group/group_api_model.dart';
import 'package:ticktrack/state/cache_store.dart';
import 'package:blvckleg_dart_core/models/user/user_model.dart';
import 'package:blvckleg_dart_core/service/auth_backend_service.dart';

class MemberDirectory {
  static final MemberDirectory _instance = MemberDirectory._privateConstructor();
  factory MemberDirectory() => _instance;
  MemberDirectory._privateConstructor();

  final Map<int, List<User>> _membersByGroup = {};

  User? get _ownUser =>
      CacheStore().readItem(CacheKey.ownUser(), User.fromJson)?.item;

  int? get ownUserId => _ownUser?.id;

  Future<void> ensureOwnUserLoaded() async {
    if (_ownUser != null) {
      return;
    }
    try {
      final User ownUser = await AuthBackend().getOwnUser();
      await CacheStore().writeItem(CacheKey.ownUser(), ownUser);
    } catch (_) {
      return;
    }
  }

  List<User> cachedMembersOf(int? groupId) {
    if (groupId == null) {
      return _ownUserAsList();
    }
    final List<User>? inMemory = _membersByGroup[groupId];
    if (inMemory != null) {
      return inMemory;
    }
    final cached =
        CacheStore().readItem(CacheKey.groupDetails(groupId), Group.fromJson);
    return cached?.item.members ?? const [];
  }

  Future<List<User>> membersOf(int? groupId) async {
    await ensureOwnUserLoaded();
    if (groupId == null) {
      return _ownUserAsList();
    }
    try {
      final Group group = await Backend().getGroup(groupId);
      await CacheStore().writeItem(CacheKey.groupDetails(groupId), group);
      _membersByGroup[groupId] = group.members;
      return group.members;
    } catch (_) {
      return cachedMembersOf(groupId);
    }
  }

  String? usernameOf(int? userId, int? groupId) {
    if (userId == null) {
      return null;
    }
    for (final User member in cachedMembersOf(groupId)) {
      if (member.id == userId) {
        return member.username;
      }
    }
    return null;
  }

  void clear() {
    _membersByGroup.clear();
  }

  List<User> _ownUserAsList() {
    final User? ownUser = _ownUser;
    return ownUser != null ? [ownUser] : const [];
  }
}
