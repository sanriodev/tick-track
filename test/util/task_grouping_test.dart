import 'package:flutter_test/flutter_test.dart';
import 'package:ticktrack/enum/shopping_category_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/util/task_grouping.dart';

Task buildTask(int id, {bool isDone = false, DateTime? dueDate, String? category}) {
  return Task(
    id: id,
    title: 'Task $id',
    isDone: isDone,
    dueDate: dueDate,
    category: category,
  );
}

void main() {
  group('openTasksInDisplayOrder', () {
    final List<Task> tasks = [
      buildTask(1, dueDate: DateTime(2026, 5, 3)),
      buildTask(2),
      buildTask(3, isDone: true),
      buildTask(4, dueDate: DateTime(2026, 5, 2)),
    ];

    test('keeps the server order for standard lists', () {
      expect(
        openTasksInDisplayOrder(TaskListKind.standard, tasks).map((t) => t.id),
        [1, 2, 4],
      );
    });

    test('sorts chores by due date with undated last', () {
      expect(
        openTasksInDisplayOrder(TaskListKind.chores, tasks).map((t) => t.id),
        [4, 1, 2],
      );
    });
  });

  test('groupByCategory follows the aisle order and puts unknown last', () {
    final List<CategorySection> sections = groupByCategory([
      buildTask(1, category: 'drinks'),
      buildTask(2),
      buildTask(3, category: 'produce'),
      buildTask(4, category: 'drinks'),
      buildTask(5, category: 'unknown-from-future'),
    ]);
    expect(sections.map((section) => section.category), [
      ShoppingCategory.produce,
      ShoppingCategory.drinks,
      null,
    ]);
    expect(sections[1].tasks.map((t) => t.id), [1, 4]);
    expect(sections[2].tasks.map((t) => t.id), [2, 5]);
  });

  group('reorderedIds', () {
    final List<Task> tasks = [buildTask(1), buildTask(2), buildTask(3)];

    test('moves an item down', () {
      expect(reorderedIds(tasks, 0, 2), [2, 3, 1]);
    });

    test('moves an item up', () {
      expect(reorderedIds(tasks, 2, 0), [3, 1, 2]);
    });
  });
}
