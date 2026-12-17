import 'package:ticktrack/enum/task_list_kind_enum.dart';
import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/tasklist/dto/create_task_list_dto.dart';
import 'package:ticktrack/state/group_context.dart';
import 'package:flutter/material.dart';

class CreateTaskListSheet extends StatefulWidget {
  final String initialName;

  const CreateTaskListSheet({super.key, this.initialName = ''});

  @override
  State<CreateTaskListSheet> createState() => _CreateTaskListSheetState();
}

class _CreateTaskListSheetState extends State<CreateTaskListSheet> {
  late final TextEditingController _nameController;
  TaskListKind _kind = TaskListKind.standard;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _selectKind(TaskListKind kind) {
    final bool nameIsDefault = _nameController.text.trim().isEmpty ||
        TaskListKind.values
            .any((option) => option.label(context.l10n) == _nameController.text);
    setState(() => _kind = kind);
    if (nameIsDefault && kind != TaskListKind.standard) {
      _nameController.text = kind.label(context.l10n);
    }
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.nameRequired)),
      );
      return;
    }
    Navigator.of(context).pop(CreateTaskListDto(
      name: name,
      kind: _kind,
      groupId: GroupContext().activeGroup?.id,
    ));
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.taskListNew, style: theme.primaryTextTheme.titleMedium),
          const SizedBox(height: 16),
          SegmentedButton<TaskListKind>(
            segments: TaskListKind.values
                .map((TaskListKind kind) => ButtonSegment(
                      value: kind,
                      icon: Icon(kind.icon),
                      label: Text(kind.label(l10n)),
                    ))
                .toList(),
            selected: {_kind},
            showSelectedIcon: false,
            onSelectionChanged: (Set<TaskListKind> selection) =>
                _selectKind(selection.first),
          ),
          const SizedBox(height: 8),
          Text(
            _kind.description(l10n),
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _submit(),
            style: theme.primaryTextTheme.bodySmall,
            decoration: InputDecoration(labelText: l10n.taskListName),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child:
                    Text(l10n.cancel, style: theme.primaryTextTheme.titleSmall),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _submit,
                child: Text(
                  l10n.create,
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
    );
  }
}
