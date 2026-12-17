import 'package:ticktrack/enum/shopping_category_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';
import 'package:ticktrack/enum/task_recurrence_enum.dart';
import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/ui/sheet_text.dart';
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

class TaskSuggestion {
  final String title;
  final String? category;

  const TaskSuggestion({required this.title, this.category});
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
  List<TaskSuggestion> suggestions = const [],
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
      suggestions: suggestions,
    ),
  );
}

class _TaskEditSheet extends StatefulWidget {
  final TaskListKind kind;
  final List<User> members;
  final Task? task;
  final bool canDelete;
  final List<TaskSuggestion> suggestions;

  const _TaskEditSheet({
    required this.kind,
    required this.members,
    required this.canDelete,
    required this.suggestions,
    this.task,
  });

  @override
  State<_TaskEditSheet> createState() => _TaskEditSheetState();
}

class _TaskEditSheetState extends State<_TaskEditSheet> {
  static const int _maxVisibleSuggestions = 12;

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  int? _assigneeId;
  DateTime? _dueDate;
  late TaskRecurrence _recurrence;
  late List<int> _rotationMemberIds;
  String? _category;

  bool get _isNewTask => widget.task == null;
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
    if (_isNewTask && _isChoreList) {
      _dueDate = today();
    }
    _titleController.addListener(_onTitleChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _onTitleChanged() {
    setState(() {});
  }

  List<TaskSuggestion> get _matchingSuggestions {
    final String typed = _titleController.text.trim().toLowerCase();
    return widget.suggestions
        .where((suggestion) =>
            suggestion.title.toLowerCase().contains(typed) &&
            suggestion.title.toLowerCase() != typed)
        .take(_maxVisibleSuggestions)
        .toList();
  }

  void _applySuggestion(TaskSuggestion suggestion) {
    _titleController.text = suggestion.title;
    _titleController.selection =
        TextSelection.collapsed(offset: suggestion.title.length);
    setState(() => _category = suggestion.category ?? _category);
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
      if (!_rotationMemberIds.remove(memberId)) {
        _rotationMemberIds.add(memberId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final SheetText text = SheetText.of(context);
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
            Text(_isNewTask ? l10n.taskNew : l10n.taskEdit,
                style: text.heading),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              autofocus: _isNewTask,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: text.body,
              decoration: text.field(l10n.title),
            ),
            if (_isNewTask && _matchingSuggestions.isNotEmpty)
              _buildSuggestions(text),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: text.body,
              decoration: text.field(l10n.contentOptional),
            ),
            if (_isShoppingList) ..._buildCategoryPicker(text, l10n),
            if (_hasSeveralMembers && !_isShoppingList)
              ..._buildAssigneePicker(text, l10n),
            if (!_isShoppingList) ..._buildSchedule(text, l10n),
            if (_isChoreList && _recurrence.repeats && _hasSeveralMembers)
              ..._buildRotationPicker(text, l10n),
            const SizedBox(height: 20),
            _buildActions(text, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(SheetText text, AppLocalizations l10n) {
    return Row(
      children: [
        if (widget.canDelete)
          TextButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(const TaskDeleteRequested()),
            icon: const Icon(PhosphorIconsRegular.trash,
                color: Colors.red, size: 18),
            label: Text(l10n.delete,
                style: text.button?.copyWith(color: Colors.red)),
          ),
        const Spacer(),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel, style: text.button),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _submit,
          child: Text(_isNewTask ? l10n.create : l10n.save,
              style: text.primaryButton),
        ),
      ],
    );
  }

  Widget _sectionLabel(SheetText text, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(label.toUpperCase(), style: text.sectionLabel),
    );
  }

  Widget _chip({
    required SheetText text,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Widget? avatar,
  }) {
    return ChoiceChip(
      avatar: avatar,
      label: Text(label),
      labelStyle: text.body,
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildSuggestions(SheetText text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: _matchingSuggestions
            .map((suggestion) => ActionChip(
                  avatar: const Icon(PhosphorIconsRegular.arrowCounterClockwise,
                      size: 14),
                  label: Text(suggestion.title),
                  labelStyle: text.body,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _applySuggestion(suggestion),
                ))
            .toList(),
      ),
    );
  }

  List<Widget> _buildCategoryPicker(SheetText text, AppLocalizations l10n) {
    return [
      _sectionLabel(text, l10n.shoppingCategory),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: ShoppingCategory.values.map((ShoppingCategory category) {
          final bool selected = _category == category.name;
          return _chip(
            text: text,
            avatar: Icon(category.icon, size: 16),
            label: category.label(l10n),
            selected: selected,
            onTap: () =>
                setState(() => _category = selected ? null : category.name),
          );
        }).toList(),
      ),
    ];
  }

  List<Widget> _buildAssigneePicker(SheetText text, AppLocalizations l10n) {
    return [
      _sectionLabel(text, l10n.taskAssignee),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          _chip(
            text: text,
            label: l10n.taskAssigneeNobody,
            selected: _assigneeId == null,
            onTap: () => setState(() => _assigneeId = null),
          ),
          ...widget.members.map((User member) => _chip(
                text: text,
                avatar: UserAvatarWidget(
                  userId: member.id,
                  username: member.username,
                  radius: 10,
                ),
                label: member.username,
                selected: _assigneeId == member.id,
                onTap: () => setState(() => _assigneeId = member.id),
              )),
        ],
      ),
    ];
  }

  List<Widget> _buildSchedule(SheetText text, AppLocalizations l10n) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return [
      _sectionLabel(text, l10n.taskDueDate),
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
                style: text.body,
              ),
            ),
          ),
          if (_dueDate != null)
            IconButton(
              tooltip: l10n.taskClearDueDate,
              onPressed: () => setState(() => _dueDate = null),
              icon: const Icon(Icons.close, size: 20),
            ),
        ],
      ),
      _sectionLabel(text, l10n.taskRecurrence),
      DropdownButtonFormField<TaskRecurrence>(
        initialValue: _recurrence,
        style: text.body,
        decoration: const InputDecoration(isDense: true),
        items: TaskRecurrence.values
            .map((TaskRecurrence recurrence) => DropdownMenuItem(
                  value: recurrence,
                  child: Text(recurrence.label(l10n), style: text.body),
                ))
            .toList(),
        onChanged: (TaskRecurrence? value) =>
            setState(() => _recurrence = value ?? TaskRecurrence.none),
      ),
      if (_recurrence.repeats)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(l10n.taskRecurrenceHint, style: text.hint),
        ),
    ];
  }

  List<Widget> _buildRotationPicker(SheetText text, AppLocalizations l10n) {
    return [
      _sectionLabel(text, l10n.choreRotation),
      Text(l10n.choreRotationHint, style: text.hint),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: widget.members.map((User member) {
          final int order = _rotationMemberIds.indexOf(member.id);
          return _chip(
            text: text,
            avatar: order >= 0
                ? CircleAvatar(
                    radius: 10,
                    child: Text('${order + 1}', style: text.hint),
                  )
                : UserAvatarWidget(
                    userId: member.id,
                    username: member.username,
                    radius: 10,
                  ),
            label: member.username,
            selected: order >= 0,
            onTap: () => _toggleRotationMember(member.id),
          );
        }).toList(),
      ),
    ];
  }
}
