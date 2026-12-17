import 'package:ticktrack/enum/shopping_category_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';
import 'package:ticktrack/enum/task_recurrence_enum.dart';
import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/ui/theme.dart';
import 'package:ticktrack/util/date_only.dart';
import 'package:ticktrack/widgets/user_avatar_widget.dart';
import 'package:blvckleg_dart_core/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class TaskDraft {
  final String title;
  final String? content;
  final int? assigneeId;
  final DateTime? dueDate;
  final TaskRecurrence recurrence;
  final List<int> rotationMemberIds;
  final String? category;

  const TaskDraft({
    required this.title,
    this.content,
    this.assigneeId,
    this.dueDate,
    this.recurrence = TaskRecurrence.none,
    this.rotationMemberIds = const [],
    this.category,
  });

  void applyTo(Task task) {
    task.title = title;
    task.content = content;
    task.assigneeId = assigneeId;
    task.dueDate = dueDate;
    task.recurrence = recurrence;
    task.rotationMemberIds = rotationMemberIds;
    task.category = category;
  }
}

sealed class TaskEditOutcome {
  const TaskEditOutcome();
}

class TaskSaved extends TaskEditOutcome {
  final TaskDraft draft;
  const TaskSaved(this.draft);
}

class TaskDeleteRequested extends TaskEditOutcome {
  const TaskDeleteRequested();
}

Future<TaskEditOutcome?> showTaskEditSheet(
  BuildContext context, {
  required TaskListKind kind,
  required List<User> members,
  Task? task,
  bool canDelete = false,
}) {
  return showModalBottomSheet<TaskEditOutcome>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: bottomSheetShape,
    builder: (BuildContext sheetContext) => _TaskEditSheet(
      kind: kind,
      members: members,
      task: task,
      canDelete: canDelete,
    ),
  );
}

class _TaskEditSheet extends StatefulWidget {
  final TaskListKind kind;
  final List<User> members;
  final Task? task;
  final bool canDelete;

  const _TaskEditSheet({
    required this.kind,
    required this.members,
    required this.canDelete,
    this.task,
  });

  @override
  State<_TaskEditSheet> createState() => _TaskEditSheetState();
}

class _TaskEditSheetState extends State<_TaskEditSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  int? _assigneeId;
  DateTime? _dueDate;
  late TaskRecurrence _recurrence;
  late List<int> _rotationMemberIds;
  String? _category;

  bool get _isChoreList => widget.kind == TaskListKind.chores;
  bool get _isShoppingList => widget.kind == TaskListKind.shopping;
  bool get _hasSeveralMembers => widget.members.length > 1;

  @override
  void initState() {
    super.initState();
    final Task? task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _contentController = TextEditingController(text: task?.content ?? '');
    _assigneeId = task?.assigneeId;
    _dueDate = task?.dueDate;
    _recurrence = task?.recurrence ??
        (_isChoreList ? TaskRecurrence.weekly : TaskRecurrence.none);
    _rotationMemberIds = List<int>.of(task?.rotationMemberIds ?? const []);
    _category = task?.category;
    if (task == null && _isChoreList) {
      _dueDate = today();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.titleRequired)),
      );
      return;
    }
    final String content = _contentController.text.trim();
    final List<int> rotation = _recurrence.repeats ? _rotationMemberIds : [];
    Navigator.of(context).pop(TaskSaved(TaskDraft(
      title: title,
      content: content.isEmpty ? null : content,
      assigneeId: _assigneeId ?? (rotation.isNotEmpty ? rotation.first : null),
      dueDate: _dueDate,
      recurrence: _recurrence,
      rotationMemberIds: rotation,
      category: _category,
    )));
  }

  Future<void> _pickDueDate() async {
    final DateTime initial = _dueDate ?? today();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 1),
      lastDate: DateTime(initial.year + 5),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _toggleRotationMember(int memberId) {
    setState(() {
      if (_rotationMemberIds.contains(memberId)) {
        _rotationMemberIds.remove(memberId);
      } else {
        _rotationMemberIds.add(memberId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.task == null ? l10n.taskNew : l10n.taskEdit,
              style: theme.primaryTextTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              autofocus: widget.task == null,
              textCapitalization: TextCapitalization.sentences,
              style: theme.primaryTextTheme.bodySmall,
              decoration: InputDecoration(labelText: l10n.title),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _contentController,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: theme.primaryTextTheme.bodySmall,
              decoration: InputDecoration(labelText: l10n.contentOptional),
            ),
            if (_isShoppingList) ..._buildCategoryPicker(l10n),
            if (_hasSeveralMembers && !_isShoppingList)
              ..._buildAssigneePicker(l10n),
            if (!_isShoppingList) ..._buildSchedule(l10n),
            if (_isChoreList && _recurrence.repeats && _hasSeveralMembers)
              ..._buildRotationPicker(l10n),
            const SizedBox(height: 20),
            Row(
              children: [
                if (widget.canDelete)
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(const TaskDeleteRequested()),
                    icon: const Icon(PhosphorIconsRegular.trash,
                        color: Colors.red),
                    label: Text(l10n.delete,
                        style: const TextStyle(color: Colors.red)),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel,
                      style: theme.primaryTextTheme.titleSmall),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submit,
                  child: Text(
                    widget.task == null ? l10n.create : l10n.save,
                    style: theme.primaryTextTheme.titleSmall?.copyWith(
                      color: theme.brightness == Brightness.light
                          ? Colors.white
                          : Colors.grey[900],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  List<Widget> _buildCategoryPicker(AppLocalizations l10n) {
    return [
      _sectionLabel(l10n.shoppingCategory),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: ShoppingCategory.values.map((ShoppingCategory category) {
          final bool selected = _category == category.name;
          return ChoiceChip(
            avatar: Icon(category.icon, size: 16),
            label: Text(category.label(l10n)),
            selected: selected,
            onSelected: (_) => setState(
              () => _category = selected ? null : category.name,
            ),
          );
        }).toList(),
      ),
    ];
  }

  List<Widget> _buildAssigneePicker(AppLocalizations l10n) {
    return [
      _sectionLabel(l10n.taskAssignee),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          ChoiceChip(
            label: Text(l10n.taskAssigneeNobody),
            selected: _assigneeId == null,
            onSelected: (_) => setState(() => _assigneeId = null),
          ),
          ...widget.members.map((User member) => ChoiceChip(
                avatar: UserAvatarWidget(
                  userId: member.id,
                  username: member.username,
                  radius: 10,
                ),
                label: Text(member.username),
                selected: _assigneeId == member.id,
                onSelected: (_) => setState(() => _assigneeId = member.id),
              )),
        ],
      ),
    ];
  }

  List<Widget> _buildSchedule(AppLocalizations l10n) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return [
      _sectionLabel(l10n.taskDueDate),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _pickDueDate,
              icon: const Icon(PhosphorIconsRegular.calendarCheck, size: 18),
              label: Text(
                _dueDate == null
                    ? l10n.taskNoDueDate
                    : DateFormat.yMMMEd(locale).format(_dueDate!),
              ),
            ),
          ),
          if (_dueDate != null)
            IconButton(
              tooltip: l10n.taskClearDueDate,
              onPressed: () => setState(() => _dueDate = null),
              icon: const Icon(Icons.close),
            ),
        ],
      ),
      _sectionLabel(l10n.taskRecurrence),
      DropdownButtonFormField<TaskRecurrence>(
        initialValue: _recurrence,
        items: TaskRecurrence.values
            .map((TaskRecurrence recurrence) => DropdownMenuItem(
                  value: recurrence,
                  child: Text(recurrence.label(l10n)),
                ))
            .toList(),
        onChanged: (TaskRecurrence? value) =>
            setState(() => _recurrence = value ?? TaskRecurrence.none),
      ),
      if (_recurrence.repeats)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            l10n.taskRecurrenceHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ),
    ];
  }

  List<Widget> _buildRotationPicker(AppLocalizations l10n) {
    return [
      _sectionLabel(l10n.choreRotation),
      Text(
        l10n.choreRotationHint,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey,
            ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: widget.members.map((User member) {
          final int order = _rotationMemberIds.indexOf(member.id);
          return FilterChip(
            avatar: order >= 0
                ? CircleAvatar(radius: 10, child: Text('${order + 1}'))
                : UserAvatarWidget(
                    userId: member.id,
                    username: member.username,
                    radius: 10,
                  ),
            label: Text(member.username),
            selected: order >= 0,
            showCheckmark: false,
            onSelected: (_) => _toggleRotationMember(member.id),
          );
        }).toList(),
      ),
    ];
  }
}
