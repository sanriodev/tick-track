import 'package:flutter_test/flutter_test.dart';
import 'package:ticktrack/enum/task_recurrence_enum.dart';
import 'package:ticktrack/models/task/task_api_model.dart';

void main() {
  test('parses a task from an older backend without planning fields', () {
    final Task task = Task.fromJson({
      'id': 1,
      'title': 'Milk',
      'content': null,
      'isDone': false,
    });
    expect(task.recurrence, TaskRecurrence.none);
    expect(task.assigneeId, isNull);
    expect(task.dueDate, isNull);
    expect(task.rotationMemberIds, isEmpty);
    expect(task.isOverdue, isFalse);
  });

  test('parses planning fields', () {
    final Task task = Task.fromJson({
      'id': 2,
      'title': 'Bathroom',
      'isDone': false,
      'assigneeId': 7,
      'dueDate': '2020-01-31',
      'recurrence': 'weekly',
      'rotationMemberIds': [7, 9],
      'position': -2,
      'category': 'household',
      'completedById': null,
    });
    expect(task.assigneeId, 7);
    expect(task.dueDate, DateTime(2020, 1, 31));
    expect(task.recurrence, TaskRecurrence.weekly);
    expect(task.rotationMemberIds, [7, 9]);
    expect(task.position, -2);
    expect(task.isOverdue, isTrue);
  });

  test('falls back to no recurrence for unknown values', () {
    final Task task = Task.fromJson({
      'id': 3,
      'title': 'x',
      'isDone': false,
      'recurrence': 'hourly',
    });
    expect(task.recurrence, TaskRecurrence.none);
  });

  test('update payload leaves out server-managed fields', () {
    final Task task = Task(
      id: 4,
      title: 'Bins',
      isDone: true,
      position: 3,
      completedById: 7,
      dueDate: DateTime(2026, 2, 3),
      recurrence: TaskRecurrence.biweekly,
    );
    final Map<String, dynamic> payload = task.toUpdateJson();
    expect(payload.containsKey('position'), isFalse);
    expect(payload.containsKey('completedById'), isFalse);
    expect(payload.containsKey('completedAt'), isFalse);
    expect(payload.containsKey('taskList'), isFalse);
    expect(payload['dueDate'], '2026-02-03');
    expect(payload['recurrence'], 'biweekly');
  });

  test('cache round trip keeps every field', () {
    final Task original = Task(
      id: 5,
      title: 'Plants',
      isDone: false,
      assigneeId: 3,
      dueDate: DateTime(2026, 6, 4),
      recurrence: TaskRecurrence.monthly,
      rotationMemberIds: [3, 4],
      category: 'other',
    );
    final Task restored = Task.fromJson(original.toJson());
    expect(restored.toJson(), original.toJson());
  });
}
