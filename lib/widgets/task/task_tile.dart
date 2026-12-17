import 'package:ticktrack/enum/shopping_category_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';
import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/state/member_directory.dart';
import 'package:ticktrack/util/due_date_label.dart';
import 'package:ticktrack/widgets/task/task_meta_chip.dart';
import 'package:ticktrack/widgets/user_avatar_widget.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final TaskListKind kind;
  final int? groupId;
  final bool editable;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const TaskTile({
    super.key,
    required this.task,
    required this.kind,
    required this.groupId,
    required this.editable,
    required this.onToggle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String content = task.content?.trim() ?? '';
    final List<Widget> chips = _buildChips(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: editable ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 8, 8),
          child: Row(
            children: [
              Checkbox(
                value: task.isDone,
                onChanged:
                    editable ? (bool? value) => onToggle(value ?? false) : null,
                activeColor: theme.primaryColor,
                checkColor: theme.scaffoldBackgroundColor,
                side: const BorderSide(color: Colors.grey, width: 1.5),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: theme.primaryTextTheme.displaySmall?.copyWith(
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone
                            ? theme.primaryTextTheme.displaySmall?.color
                                ?.withValues(alpha: 0.5)
                            : null,
                      ),
                    ),
                    if (content.isNotEmpty) _buildContent(theme, content),
                    if (chips.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(spacing: 6, runSpacing: 4, children: chips),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme, String content) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        content,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: theme.primaryTextTheme.titleSmall?.copyWith(
          color: theme.primaryTextTheme.titleSmall?.color
              ?.withValues(alpha: task.isDone ? 0.4 : 0.75),
          height: 1.3,
        ),
      ),
    );
  }

  List<Widget> _buildChips(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final ShoppingCategory? category = ShoppingCategory.fromJson(task.category);
    return [
      if (task.assigneeId != null) _assigneeChip(),
      if (task.dueDate != null && !task.isDone)
        TaskMetaChip(
          icon: PhosphorIconsRegular.calendarCheck,
          label: dueDateLabel(l10n, task.dueDate!, locale),
          color: task.isOverdue ? Colors.red.shade400 : null,
        ),
      if (task.recurrence.repeats)
        TaskMetaChip(
          icon: PhosphorIconsRegular.arrowsClockwise,
          label: task.recurrence.label(l10n),
        ),
      if (kind != TaskListKind.shopping && category != null)
        TaskMetaChip(icon: category.icon, label: category.label(l10n)),
      if (task.isDone && task.completedById != null) _completedByChip(l10n),
    ];
  }

  Widget _assigneeChip() {
    final String name =
        MemberDirectory().usernameOf(task.assigneeId, groupId) ?? '?';
    return TaskMetaChip(
      label: name,
      leading: UserAvatarWidget(
        userId: task.assigneeId,
        username: name,
        radius: 7,
      ),
    );
  }

  Widget _completedByChip(AppLocalizations l10n) {
    final String name =
        MemberDirectory().usernameOf(task.completedById, groupId) ?? '?';
    return TaskMetaChip(
      icon: PhosphorIconsRegular.checkCircle,
      label: l10n.taskCompletedBy(name),
    );
  }
}
