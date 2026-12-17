import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/models/tasklist/task_list_api_model.dart';
import 'package:ticktrack/util/due_date_label.dart';
import 'package:ticktrack/util/task_grouping.dart';
import 'package:ticktrack/ui/sheet_text.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class AssignedTask {
  final Task task;
  final TaskList taskList;

  const AssignedTask({required this.task, required this.taskList});
}

List<AssignedTask> openTasksAssignedTo(int? userId, List<TaskList> taskLists) {
  if (userId == null) {
    return const [];
  }
  final List<AssignedTask> assigned = [
    for (final TaskList taskList in taskLists)
      for (final Task task in taskList.tasks)
        if (!task.isDone && task.assigneeId == userId)
          AssignedTask(task: task, taskList: taskList),
  ];
  assigned.sort((a, b) => compareByDueDate(a.task, b.task));
  return assigned;
}

class MyTasksPreviewWidget extends StatelessWidget {
  static const int _maxVisibleTasks = 5;

  final List<AssignedTask> assignedTasks;
  final ValueChanged<TaskList> onOpenList;

  const MyTasksPreviewWidget({
    super.key,
    required this.assignedTasks,
    required this.onOpenList,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color accent = theme.primaryColor;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return Card(
      elevation: 2.0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: accent.withValues(alpha: 0.3)),
                  ),
                  child: Icon(PhosphorIconsRegular.userCircleCheck,
                      color: accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.l10n.myTasks,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text('${assignedTasks.length}',
                    style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            ...assignedTasks
                .take(_maxVisibleTasks)
                .map((assigned) => _buildRow(context, assigned, locale)),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, AssignedTask assigned, String locale) {
    final Task task = assigned.task;
    return ListTile(
      titleTextStyle: SheetText.of(context).body,
      subtitleTextStyle: SheetText.of(context).hint,
      dense: true,
      contentPadding: EdgeInsets.zero,
      onTap: () => onOpenList(assigned.taskList),
      leading: Icon(assigned.taskList.kind.icon, size: 20),
      title: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(assigned.taskList.name),
      trailing: task.dueDate == null
          ? null
          : Text(
              dueDateLabel(context.l10n, task.dueDate!, locale),
              style: TextStyle(
                color: task.isOverdue ? Colors.red.shade400 : null,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}
