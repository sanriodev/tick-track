// ignore_for_file: avoid_dynamic_calls

import 'dart:convert';

import 'package:ticktrack/models/activity/activity_model.dart';
import 'package:ticktrack/models/application/availability_model.dart';
import 'package:ticktrack/models/avatar/avatar_model.dart';
import 'package:ticktrack/models/block/blocked_user_model.dart';
import 'package:ticktrack/models/calendar/calendar_event_model.dart';
import 'package:ticktrack/models/calendar/dto/create_calendar_event_dto.dart';
import 'package:ticktrack/models/calendar/dto/update_calendar_event_dto.dart';
import 'package:ticktrack/models/expense/dto/save_expense_dto.dart';
import 'package:ticktrack/models/expense/expense_balance_model.dart';
import 'package:ticktrack/models/expense/expense_model.dart';
import 'package:ticktrack/models/group/group_api_model.dart';
import 'package:ticktrack/models/search/search_result_model.dart';
import 'package:ticktrack/models/note/note_api_model.dart';
import 'package:ticktrack/models/note/note_attachment_model.dart';
import 'package:ticktrack/models/task/dto/create_task_dto.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/models/tasklist/dto/update_task_list_dto.dart';
import 'package:ticktrack/models/tasklist/task_list_api_model.dart';
import 'package:ticktrack/models/note/dto/create_note_dto.dart';
import 'package:ticktrack/models/tasklist/dto/create_task_list_dto.dart';
import 'package:ticktrack/models/note/dto/update_note_dto.dart';
import 'package:ticktrack/state/connectivity_status.dart';
import 'package:blvckleg_dart_core/abstract/backend_abstract.dart';
import 'package:http/http.dart' show Response;

const Map<String, String> _jsonHeaders = <String, String>{
  'content-type': 'application/json; charset=utf-8',
};

class Backend extends ABackend {
  static final Backend _instance = Backend._privateConstructor();
  factory Backend() => _instance;
  Backend._privateConstructor() {
    super.init();
  }

  Response _markReachable(Response response) {
    ConnectivityStatus().reportReachable();
    return response;
  }

  @override
  Future<Response> get(
    String path, {
    Map<String, String>? headers = _jsonHeaders,
  }) async {
    return _markReachable(await super.get(path, headers: headers));
  }

  @override
  Future<Response> post(
    Object? body,
    String path, {
    Map<String, String>? headers = _jsonHeaders,
  }) async {
    return _markReachable(await super.post(body, path, headers: headers));
  }

  @override
  Future<Response> put(
    Object? body,
    String path, {
    Map<String, String>? headers = _jsonHeaders,
  }) async {
    return _markReachable(await super.put(body, path, headers: headers));
  }

  @override
  Future<Response> patch(
    Object body,
    String path, {
    Map<String, String>? headers = _jsonHeaders,
  }) async {
    return _markReachable(await super.patch(body, path, headers: headers));
  }

  @override
  Future<Response> delete(
    String path, {
    Map<String, String>? headers = _jsonHeaders,
  }) async {
    return _markReachable(await super.delete(path, headers: headers));
  }

  Future<TaskList> createTaskList(CreateTaskListDto list) async {
    final body = json.encode(list);
    final res = await post(body, 'v1/task-list/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final taskList = TaskList.fromJson(jsonData);

      return taskList;
    } else {
      throw res;
    }
  }

  Future<List<TaskList>> getAllTaskLists({int? groupId}) async {
    final res =
        await get('v1/task-list/${groupId != null ? '?groupId=$groupId' : ''}');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      var taskLists = <TaskList>[];
      taskLists = jsonData
          .map((e) => TaskList.fromJson(e as Map<String, dynamic>))
          .toList();

      return taskLists;
    } else {
      throw res;
    }
  }

  Future<TaskList> updateTaskList(UpdateTaskListDto taskList) async {
    final body = json.encode(taskList.toJson());
    final res = await put(body, 'v1/task-list/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final updatedTaskList = TaskList.fromJson(jsonData);

      return updatedTaskList;
    } else {
      throw res;
    }
  }

  Future<TaskList> deleteTaskList(int id) async {
    final res = await delete('v1/task-list/$id');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final taskList = TaskList.fromJson(jsonData);

      return taskList;
    } else {
      throw res;
    }
  }

  Future<Note> createNote(CreateNoteDto note) async {
    final body = json.encode(note.toJson());
    final res = await post(body, 'v1/note/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final note = Note.fromJson(jsonData);

      return note;
    } else {
      throw res;
    }
  }

  Future<List<Note>> getAllNotes({int? groupId}) async {
    final res =
        await get('v1/note/${groupId != null ? '?groupId=$groupId' : ''}');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      var notes = <Note>[];
      notes = jsonData
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList();

      return notes;
    } else {
      throw res;
    }
  }

  Future<Note> getNote(int id) async {
    final res = await get('v1/note/$id');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final note = Note.fromJson(jsonData);

      return note;
    } else {
      throw res;
    }
  }

  Future<Note> updateNote(UpdateNoteDto note) async {
    final body = json.encode(note.toJson());
    final res = await put(body, 'v1/note/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final updatedNote = Note.fromJson(jsonData);

      return updatedNote;
    } else {
      throw res;
    }
  }

  Future<Note> deleteNote(int id) async {
    final res = await delete('v1/note/$id');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final note = Note.fromJson(jsonData);

      return note;
    } else {
      throw res;
    }
  }

  Future<Task> createTask(CreateTaskDto task) async {
    final body = json.encode(task.toJson());
    final res = await post(body, 'v1/task/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final createdTask = Task.fromJson(jsonData);

      return createdTask;
    } else {
      throw res;
    }
  }

  Future<List<Task>> getAllTasks({int? groupId}) async {
    final res =
        await get('v1/task/${groupId != null ? '?groupId=$groupId' : ''}');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      var tasks = <Task>[];
      tasks = jsonData
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();

      return tasks;
    } else {
      throw res;
    }
  }

  Future<List<Task>> getAllTasksForList(int taskListId) async {
    final res = await get('v1/task/list/$taskListId');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      var tasks = <Task>[];
      tasks = jsonData
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();

      return tasks;
    } else {
      throw res;
    }
  }

  Future<Task> updateTask(Task task) async {
    final body = json.encode(task.toUpdateJson());
    final res = await put(body, 'v1/task/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final updatedTask = Task.fromJson(jsonData);

      return updatedTask;
    } else {
      throw res;
    }
  }

  Future<Task> deleteTask(int id) async {
    final res = await delete('v1/task/$id');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;

      final task = Task.fromJson(jsonData);

      return task;
    } else {
      throw res;
    }
  }

  dynamic _decodeDataOrThrow(Response res) {
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw res;
    }
    return json.decode(utf8.decode(res.bodyBytes))['data'];
  }

  Future<List<Task>> reorderTasks(int taskListId, List<int> taskIds) async {
    final body = json.encode({'taskListId': taskListId, 'taskIds': taskIds});
    final data = _decodeDataOrThrow(await put(body, 'v1/task/reorder'));
    return (data as List<dynamic>)
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> deleteCompletedTasks(int taskListId) async {
    final data = _decodeDataOrThrow(
      await delete('v1/task/list/$taskListId/completed'),
    );
    return (data as Map<String, dynamic>)['deleted'] as int;
  }

  Future<List<Expense>> getExpenses(int groupId) async {
    final data = _decodeDataOrThrow(await get('v1/expense/?groupId=$groupId'));
    return (data as List<dynamic>)
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ExpenseBalance> getExpenseBalance(int groupId) async {
    final data = _decodeDataOrThrow(
      await get('v1/expense/balance?groupId=$groupId'),
    );
    return ExpenseBalance.fromJson(data as Map<String, dynamic>);
  }

  Future<Expense> saveExpense(SaveExpenseDto expense) async {
    final body = json.encode(expense.toJson());
    final res = expense.isUpdate
        ? await put(body, 'v1/expense/')
        : await post(body, 'v1/expense/');
    return Expense.fromJson(_decodeDataOrThrow(res) as Map<String, dynamic>);
  }

  Future<void> deleteExpense(int id) async {
    _decodeDataOrThrow(await delete('v1/expense/$id'));
  }

  Future<Expense> settleUp({
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required int amountCents,
  }) async {
    final body = json.encode({
      'groupId': groupId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amountCents': amountCents,
    });
    final data = _decodeDataOrThrow(await post(body, 'v1/expense/settle'));
    return Expense.fromJson(data as Map<String, dynamic>);
  }

  Future<SearchResult> search(String query, {int? groupId}) async {
    final params = <String>[
      'q=${Uri.encodeQueryComponent(query)}',
      if (groupId != null) 'groupId=$groupId',
    ].join('&');
    final data = _decodeDataOrThrow(await get('v1/search/?$params'));
    return SearchResult.fromJson(data as Map<String, dynamic>);
  }

  Future<List<EventlogMessage<dynamic>>> getActivity(
    String filterMode, {
    int? groupId,
  }) async {
    if (filterMode != 'own' && filterMode != 'any') {
      throw 'Invalid filter mode';
    }
    final res = await get(
      'v1/activity/?filterMode=$filterMode${groupId != null ? '&groupId=$groupId' : ''}',
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data'];
      final activity = (jsonData as List<dynamic>)
          .map((e) =>
              EventlogMessage<dynamic>.fromJson(e as Map<String, dynamic>))
          .toList();
      return activity;
    } else {
      throw res;
    }
  }

  Future<void> setActivityPrivacy(bool publicActivity) async {
    final body = '';
    final res = await patch(
      body,
      'v1/activity/public-activity?publicActivity=$publicActivity',
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<List<Group>> getMyGroups() async {
    final res = await get('v1/group/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      return jsonData
          .map((e) => Group.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw res;
    }
  }

  Future<Group> getGroup(int id) async {
    final res = await get('v1/group/$id');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return Group.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<Group> createGroup(String name) async {
    final body = json.encode({'name': name});
    final res = await post(body, 'v1/group/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return Group.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<Group> joinGroup(String joinCode) async {
    final body = json.encode({'joinCode': joinCode});
    final res = await post(body, 'v1/group/join');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return Group.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<Group> transferGroupOwnership(int groupId, int newOwnerId) async {
    final body = json.encode({'userId': newOwnerId.toString()});
    final res = await patch(body, 'v1/group/$groupId/owner');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return Group.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<Group> removeGroupMember(int groupId, int userId) async {
    final res = await delete('v1/group/$groupId/members/$userId');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return Group.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<void> reportContent(
    String entityType,
    int entityId, {
    String? reason,
  }) async {
    final body = json.encode({
      'entityType': entityType,
      'entityId': entityId,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
    final res = await post(body, 'v1/report/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<void> blockUser(int userId) async {
    final body = json.encode({'userId': userId.toString()});
    final res = await post(body, 'v1/block/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<void> unblockUser(int userId) async {
    final res = await delete('v1/block/$userId');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<List<BlockedUser>> getBlockedUsers() async {
    final res = await get('v1/block/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      return jsonData
          .map((e) => BlockedUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw res;
    }
  }

  Future<Group?> leaveGroup(int id) async {
    final res = await post('', 'v1/group/$id/leave');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data'];
      if (jsonData == null) {
        return null;
      }
      return Group.fromJson(jsonData as Map<String, dynamic>);
    } else {
      throw res;
    }
  }

  Future<void> register(String username, String email, String password) async {
    final body = json.encode({
      'username': username,
      'email': email,
      'password': password,
    });
    final res = await post(body, 'v1/application/register');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<void> confirmRegistration(String code,
      {String? email, String? username}) async {
    final body = json.encode({
      if (email != null) 'email': email,
      if (username != null) 'username': username,
      'code': code,
    });
    final res = await post(body, 'v1/application/confirm');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<String> resendConfirmationCode({
    String? email,
    String? username,
  }) async {
    final body = json.encode({
      if (email != null) 'email': email,
      if (username != null) 'username': username,
    });
    final res = await post(body, 'v1/application/resend-code');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return jsonData['email'] as String;
    } else {
      throw res;
    }
  }

  Future<void> requestPasswordReset({String? email, String? username}) async {
    final body = json.encode({
      if (email != null) 'email': email,
      if (username != null) 'username': username,
    });
    final res = await post(body, 'v1/application/forgot-password');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<String> verifyPasswordResetCode(
    String code, {
    String? email,
    String? username,
  }) async {
    final body = json.encode({
      if (email != null) 'email': email,
      if (username != null) 'username': username,
      'code': code,
    });
    final res = await post(body, 'v1/application/forgot-password/verify');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return jsonData['resetToken'] as String;
    } else {
      throw res;
    }
  }

  Future<void> resetPassword(String resetToken, String password) async {
    final body = json.encode({
      'resetToken': resetToken,
      'password': password,
    });
    final res = await post(body, 'v1/application/reset-password');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<void> deleteOwnAccount() async {
    final res = await delete('v1/account/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  /// Renames the logged in account and returns the name the backend stored.
  ///
  /// Like [changeOwnPassword] this goes through the backend's own endpoint
  /// instead of the auth lib's `PATCH v2/user/:id`, which cannot work for a
  /// self service change: its own-check compares the token id against the body
  /// id, and the backend's whitelisting pipe strips that body id.
  Future<String> changeOwnUsername(String username) async {
    final body = json.encode({'username': username});
    final res = await patch(body, 'v1/account/username');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return jsonData['username'] as String;
    } else {
      throw res;
    }
  }

  Future<void> changeOwnPassword(String password) async {
    final body = json.encode({'password': password});
    final res = await post(body, 'v1/auth/change-password');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<NoteAttachment> createNoteAttachment(
    int noteId,
    String imageBase64,
  ) async {
    final body = json.encode({'noteId': noteId, 'imageBase64': imageBase64});
    final res = await post(body, 'v1/note-attachment/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return NoteAttachment.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<List<NoteAttachment>> getNoteAttachments(int noteId) async {
    final res = await get('v1/note-attachment/?noteId=$noteId');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      return jsonData
          .map((e) => NoteAttachment.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw res;
    }
  }

  Future<NoteAttachmentData?> getNoteAttachment(int attachmentId) async {
    final res = await get('v1/note-attachment/$attachmentId');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return NoteAttachmentData.fromJson(jsonData);
    }
    if (res.statusCode == 404) {
      return null;
    }
    throw res;
  }

  Future<void> deleteNoteAttachment(int attachmentId) async {
    final res = await delete('v1/note-attachment/$attachmentId');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<List<CalendarOccurrence>> getCalendarEvents({
    int? groupId,
    required DateTime from,
    required DateTime to,
  }) async {
    final query = <String>[
      if (groupId != null) 'groupId=$groupId',
      'from=${Uri.encodeQueryComponent(from.toUtc().toIso8601String())}',
      'to=${Uri.encodeQueryComponent(to.toUtc().toIso8601String())}',
    ].join('&');
    final res = await get('v1/calendar-event/?$query');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      return jsonData
          .map((e) => CalendarOccurrence.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw res;
    }
  }

  Future<CalendarEvent> createCalendarEvent(
    CreateCalendarEventDto event,
  ) async {
    final body = json.encode(event.toJson());
    final res = await post(body, 'v1/calendar-event/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return CalendarEvent.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<CalendarEvent> updateCalendarEvent(
    UpdateCalendarEventDto event,
  ) async {
    final body = json.encode(event.toJson());
    final res = await put(body, 'v1/calendar-event/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return CalendarEvent.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<CalendarEvent> deleteCalendarEvent(int id) async {
    final res = await delete('v1/calendar-event/$id');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return CalendarEvent.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<AvatarMeta> setOwnAvatar(String imageBase64) async {
    final body = json.encode({'imageBase64': imageBase64});
    final res = await put(body, 'v1/avatar/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return AvatarMeta.fromJson(jsonData);
    } else {
      throw res;
    }
  }

  Future<void> deleteOwnAvatar() async {
    final res = await delete('v1/avatar/');

    if (res.statusCode == 200 || res.statusCode == 201) {
      return;
    } else {
      throw res;
    }
  }

  Future<Avatar?> getAvatar(int userId) async {
    final res = await get('v1/avatar/$userId');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return Avatar.fromJson(jsonData);
    }
    if (res.statusCode == 404) {
      return null;
    }
    throw res;
  }

  Future<List<AvatarMeta>> getAvatarMeta(Iterable<int> userIds) async {
    if (userIds.isEmpty) {
      return [];
    }
    final res = await get('v1/avatar/?userIds=${userIds.join(',')}');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as List<dynamic>;
      return jsonData
          .map((e) => AvatarMeta.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw res;
    }
  }

  Future<Availability> checkAvailability({
    String? username,
    String? email,
  }) async {
    final query = <String>[
      if (username != null) 'username=${Uri.encodeQueryComponent(username)}',
      if (email != null) 'email=${Uri.encodeQueryComponent(email)}',
    ].join('&');
    final res = await get('v1/application/check-username?$query');

    if (res.statusCode == 200 || res.statusCode == 201) {
      final jsonData = await json.decode(utf8.decode(res.bodyBytes))['data']
          as Map<String, dynamic>;
      return Availability.fromJson(jsonData);
    } else {
      throw res;
    }
  }
}
