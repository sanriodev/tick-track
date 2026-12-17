import 'package:ticktrack/enum/shopping_category_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';
import 'package:ticktrack/models/task/task_api_model.dart';

class CategorySection {
  final ShoppingCategory? category;
  final List<Task> tasks;

  const CategorySection({required this.category, required this.tasks});
}

int compareByDueDate(Task a, Task b) {
  if (a.dueDate == null && b.dueDate == null) {
    return 0;
  }
  if (a.dueDate == null) {
    return 1;
  }
  if (b.dueDate == null) {
    return -1;
  }
  return a.dueDate!.compareTo(b.dueDate!);
}

List<Task> openTasksInDisplayOrder(TaskListKind kind, List<Task> tasks) {
  final List<Task> open = tasks.where((task) => !task.isDone).toList();
  if (kind == TaskListKind.chores) {
    open.sort(compareByDueDate);
  }
  return open;
}

List<CategorySection> groupByCategory(List<Task> tasks) {
  final Map<ShoppingCategory?, List<Task>> grouped = {};
  for (final Task task in tasks) {
    grouped
        .putIfAbsent(ShoppingCategory.fromJson(task.category), () => [])
        .add(task);
  }
  final List<ShoppingCategory?> order = [...ShoppingCategory.values, null];
  return order
      .where(grouped.containsKey)
      .map((category) =>
          CategorySection(category: category, tasks: grouped[category]!))
      .toList();
}

List<int> reorderedIds(List<Task> tasks, int oldIndex, int newIndex) {
  final List<Task> reordered = List<Task>.of(tasks);
  final Task moved = reordered.removeAt(oldIndex);
  reordered.insert(newIndex, moved);
  return reordered.map((task) => task.id).toList();
}
