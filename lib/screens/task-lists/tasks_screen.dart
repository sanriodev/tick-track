// ignore_for_file: use_build_context_synchronously

import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/backend/service/backend_service.dart';
import 'package:ticktrack/state/cache_store.dart';
import 'package:ticktrack/enum/privacy_mode_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';
import 'package:ticktrack/models/task/dto/create_task_dto.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/models/tasklist/dto/update_task_list_dto.dart';
import 'package:ticktrack/models/tasklist/task_list_api_model.dart';
import 'package:ticktrack/state/group_context.dart';
import 'package:ticktrack/state/member_directory.dart';
import 'package:ticktrack/state/shopping_history_store.dart';
import 'package:ticktrack/util/due_date_label.dart';
import 'package:ticktrack/util/haptics.dart';
import 'package:ticktrack/util/helpers.dart';
import 'package:ticktrack/util/report_helper.dart';
import 'package:ticktrack/util/task_grouping.dart';
import 'package:ticktrack/widgets/empty_state_widget.dart';
import 'package:ticktrack/widgets/group/group_context_switcher.dart';
import 'package:ticktrack/widgets/skeleton/skeleton_card.dart';
import 'package:ticktrack/widgets/slidable_underlay.dart';
import 'package:ticktrack/widgets/task/task_edit_sheet.dart';
import 'package:ticktrack/widgets/task/task_tile.dart';
import 'package:blvckleg_dart_core/models/user/user_model.dart';
import 'package:blvckleg_dart_core/service/auth_backend_service.dart';
import 'package:ticktrack/ui/sheet_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';

enum _ListAction { clearCompleted, changeKind }

final class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Task> _tasks = [];
  List<User> _members = [];
  final Set<int> _pendingDeletionIds = {};
  late TaskList list;
  bool isLoading = true;
  bool _initialized = false;

  bool get _isOwnList =>
      list.user?.username == AuthBackend().loggedInUser?.user?.username;

  bool get _canEdit =>
      _isOwnList ||
      (list.privacyMode != PrivacyMode.protected &&
          list.privacyMode != PrivacyMode.private);

  List<Task> get _visibleTasks =>
      _tasks.where((task) => !_pendingDeletionIds.contains(task.id)).toList();

  List<Task> get _openTasks =>
      openTasksInDisplayOrder(list.kind, _visibleTasks);

  List<Task> get _completedTasks =>
      _visibleTasks.where((task) => task.isDone).toList();

  @override
  void initState() {
    super.initState();
    GroupContext().addListener(_onGroupContextChanged);
  }

  @override
  void dispose() {
    GroupContext().removeListener(_onGroupContextChanged);
    super.dispose();
  }

  void _onGroupContextChanged() {
    if (mounted) {
      navigateToRoute(context, 'task-lists');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    final extra = GoRouterState.of(context).extra;
    if (extra is TaskList) {
      list = extra;
      _initialized = true;
      _members = MemberDirectory().cachedMembersOf(list.groupId);
      _loadMembers();
      _getTasksForList();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.taskListMissingParameter)),
      );
      Navigator.of(context).pop();
    });
  }

  Future<void> _loadMembers() async {
    final List<User> members = await MemberDirectory().membersOf(list.groupId);
    if (mounted) {
      setState(() => _members = members);
    }
  }

  Future<void> _getTasksForList() async {
    final String cacheKey = CacheKey.tasksForList(list.id);
    final cached = CacheStore().readList(cacheKey, Task.fromJson);

    if (cached != null) {
      _showTasks(cached.items);
    } else {
      setState(() => isLoading = true);
    }

    try {
      final List<Task> fresh = await Backend().getAllTasksForList(list.id);
      await CacheStore().writeList(cacheKey, fresh);
      _showTasks(fresh);
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        await showBackendError(context, e, context.l10n.actionFailed,
            alertWhenOffline: false);
      }
    }
  }

  void _showTasks(List<Task> tasks) {
    if (!mounted) {
      return;
    }
    setState(() {
      isLoading = false;
      _tasks = tasks;
    });
  }

  void _replaceTask(Task updated) {
    final int index = _tasks.indexWhere((task) => task.id == updated.id);
    if (index < 0) {
      return;
    }
    updated.taskList ??= _tasks[index].taskList;
    updated.position ??= _tasks[index].position;
    setState(() => _tasks[index] = updated);
    CacheStore().writeList(CacheKey.tasksForList(list.id), _tasks);
  }

  Future<void> _create(CreateTaskDto data) async {
    try {
      final Task created = await Backend().createTask(data);
      created.taskList ??= list;
      setState(() => _tasks = [created, ..._tasks]);
      await _rememberForSuggestions(created);
    } catch (e) {
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  Future<void> _rememberForSuggestions(Task task) async {
    if (list.kind != TaskListKind.shopping) {
      return;
    }
    await ShoppingHistoryStore().remember(list.id, task.title, task.category);
  }

  Future<void> _createWithDetails() async {
    Haptics.tap();
    final TaskEditOutcome? outcome = await showTaskEditSheet(
      context,
      kind: list.kind,
      members: _members,
      suggestions: _shoppingSuggestions,
    );
    if (outcome is! TaskSaved) {
      return;
    }
    final TaskDraft draft = outcome.draft;
    await _create(CreateTaskDto(
      title: draft.title,
      content: draft.content,
      taskListId: list.id,
      assigneeId: draft.assigneeId,
      dueDate: draft.dueDate,
      recurrence: draft.recurrence,
      rotationMemberIds: draft.rotationMemberIds,
      category: draft.category ?? _rememberedCategory(draft.title),
    ));
  }

  String? _rememberedCategory(String title) {
    if (list.kind != TaskListKind.shopping) {
      return null;
    }
    return ShoppingHistoryStore().categoryFor(list.id, title);
  }

  Future<void> _toggle(Task task, bool isDone) async {
    Haptics.tick();
    final Task previous = Task.fromJson(task.toJson());
    setState(() => task.isDone = isDone);
    try {
      final Task saved = await Backend().updateTask(task);
      _replaceTask(saved);
      _announceNextRound(saved, wasCompleted: isDone);
    } catch (e) {
      _replaceTask(previous);
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  void _announceNextRound(Task saved, {required bool wasCompleted}) {
    if (!wasCompleted || !saved.recurrence.repeats || saved.isDone) {
      return;
    }
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final String when = saved.dueDate != null
        ? dueDateLabel(context.l10n, saved.dueDate!, locale)
        : saved.recurrence.label(context.l10n);
    final String? who =
        MemberDirectory().usernameOf(saved.assigneeId, list.groupId);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(who == null
          ? context.l10n.taskNextRound(when)
          : context.l10n.taskNextRoundAssigned(when, who)),
    ));
  }

  Future<void> _edit(Task task) async {
    final TaskEditOutcome? outcome = await showTaskEditSheet(
      context,
      kind: list.kind,
      members: _members,
      task: task,
      canDelete: _canEdit,
    );
    if (outcome is TaskDeleteRequested) {
      _deleteWithUndo(task);
      return;
    }
    if (outcome is! TaskSaved) {
      return;
    }
    final Task previous = Task.fromJson(task.toJson());
    setState(() => outcome.draft.applyTo(task));
    try {
      _replaceTask(await Backend().updateTask(task));
      await _rememberForSuggestions(task);
    } catch (e) {
      _replaceTask(previous);
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  void _deleteWithUndo(Task task) {
    Haptics.warning();
    setState(() => _pendingDeletionIds.add(task.id));
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger
        .showSnackBar(SnackBar(
          content: Text(context.l10n.taskDeleted(task.title)),
          action: SnackBarAction(label: context.l10n.undo, onPressed: () {}),
        ))
        .closed
        .then((SnackBarClosedReason reason) => _finishDeletion(task,
            undone: reason == SnackBarClosedReason.action));
  }

  Future<void> _finishDeletion(Task task, {required bool undone}) async {
    if (undone) {
      if (mounted) {
        setState(() => _pendingDeletionIds.remove(task.id));
      }
      return;
    }
    try {
      await Backend().deleteTask(task.id);
      _tasks.removeWhere((candidate) => candidate.id == task.id);
      _pendingDeletionIds.remove(task.id);
      await CacheStore().writeList(CacheKey.tasksForList(list.id), _tasks);
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      _pendingDeletionIds.remove(task.id);
      if (mounted) {
        setState(() {});
        await showBackendError(context, e, context.l10n.actionFailed);
      }
    }
  }

  Future<void> _reorder(int oldIndex, int newIndex) async {
    final List<Task> open = _openTasks;
    final List<int> orderedIds = reorderedIds(open, oldIndex, newIndex);
    final Map<int, Task> byId = {for (final Task task in _tasks) task.id: task};
    setState(() {
      _tasks = [
        ...orderedIds.map((id) => byId[id]!),
        ..._tasks.where((task) => !orderedIds.contains(task.id)),
      ];
    });
    try {
      _showTasks(await Backend().reorderTasks(list.id, orderedIds));
    } catch (e) {
      await showBackendError(context, e, context.l10n.actionFailed);
      await _getTasksForList();
    }
  }

  Future<void> _clearCompleted() async {
    try {
      final int deleted = await Backend().deleteCompletedTasks(list.id);
      setState(() => _tasks
          .removeWhere((task) => task.isDone && !task.recurrence.repeats));
      await CacheStore().writeList(CacheKey.tasksForList(list.id), _tasks);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tasksCleared(deleted))),
      );
    } catch (e) {
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  Future<void> _changeKind() async {
    final TaskListKind? kind = await showModalBottomSheet<TaskListKind>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: TaskListKind.values
              .map((TaskListKind option) => ListTile(
                    titleTextStyle: SheetText.of(context).body,
                    subtitleTextStyle: SheetText.of(context).hint,
                    leading: Icon(option.icon),
                    title: Text(option.label(context.l10n)),
                    subtitle: Text(option.description(context.l10n)),
                    trailing:
                        option == list.kind ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  ))
              .toList(),
        ),
      ),
    );
    if (kind == null || kind == list.kind) {
      return;
    }
    try {
      final TaskList updated = await Backend()
          .updateTaskList(UpdateTaskListDto(id: list.id, kind: kind));
      setState(() => list.kind = updated.kind);
    } catch (e) {
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  void _onListAction(_ListAction action) {
    switch (action) {
      case _ListAction.clearCompleted:
        _clearCompleted();
      case _ListAction.changeKind:
        _changeKind();
    }
  }

  List<TaskSuggestion> get _shoppingSuggestions {
    if (list.kind != TaskListKind.shopping) {
      return const [];
    }
    final Set<String> openTitles =
        _openTasks.map((task) => task.title.toLowerCase()).toSet();
    final List<TaskSuggestion> fromCompleted = _completedTasks
        .map((task) =>
            TaskSuggestion(title: task.title, category: task.category))
        .toList();
    final List<TaskSuggestion> fromHistory = ShoppingHistoryStore()
        .titlesOf(list.id)
        .map((title) => TaskSuggestion(
              title: title,
              category: ShoppingHistoryStore().categoryFor(list.id, title),
            ))
        .toList();
    final Set<String> seen = {};
    return [...fromCompleted, ...fromHistory]
        .where((suggestion) =>
            !openTitles.contains(suggestion.title.toLowerCase()))
        .where((suggestion) => seen.add(suggestion.title.toLowerCase()))
        .toList();
  }

  Widget _buildTile(Task task, {Widget? trailing}) {
    return TaskTile(
      key: ValueKey('tile-${task.id}'),
      task: task,
      kind: list.kind,
      groupId: list.groupId,
      editable: _canEdit,
      onToggle: (bool value) => _toggle(task, value),
      onTap: () => _edit(task),
      trailing: trailing,
    );
  }

  Widget _dragHandle(int index) {
    return ReorderableDragStartListener(
      index: index,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(PhosphorIconsRegular.dotsSixVertical,
            color: Colors.grey.shade500),
      ),
    );
  }

  Widget _buildSlidable(Task task, {Widget? child}) {
    return Padding(
      key: ValueKey(task.id),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          const SlidableUnderlay(endColor: Colors.red),
          Slidable(
            key: ValueKey('slidable-${task.id}'),
            endActionPane: ActionPane(
              motion: const BehindMotion(),
              extentRatio: 0.3,
              children: [
                if (_canEdit)
                  SlidableAction(
                    borderRadius: slidableEndOuterRadius,
                    onPressed: (_) => _deleteWithUndo(task),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    icon: Icons.delete,
                  )
                else
                  _reportAction(task),
              ],
            ),
            child: child ?? _buildTile(task),
          ),
        ],
      ),
    );
  }

  SlidableAction _reportAction(Task task) {
    return SlidableAction(
      borderRadius: slidableEndOuterRadius,
      onPressed: (_) => showReportContentDialog(
        context,
        entityType: 'task',
        entityId: task.id,
        entityLabel: context.l10n.task,
        authorId: list.user?.id,
        authorName: list.user?.username,
        onBlocked: () => _getTasksForList(),
      ),
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      icon: Icons.flag,
      label: context.l10n.report,
    );
  }

  Widget _sectionHeader(String label, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Text(label, style: Theme.of(context).primaryTextTheme.displayLarge),
        ],
      ),
    );
  }

  List<Widget> _buildOpenSection() {
    final List<Task> open = _openTasks;
    if (open.isEmpty) {
      return const [];
    }
    if (list.kind == TaskListKind.shopping) {
      return _buildShoppingSections(open);
    }
    final Widget header = _sectionHeader(context.l10n.sectionOpenTasks);
    if (list.kind == TaskListKind.chores || !_canEdit) {
      return [header, ...open.map(_buildSlidable)];
    }
    return [
      header,
      ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        onReorderItem: _reorder,
        children: [
          for (int index = 0; index < open.length; index++)
            _buildSlidable(
              open[index],
              child: _buildTile(open[index], trailing: _dragHandle(index)),
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildShoppingSections(List<Task> open) {
    return groupByCategory(open)
        .expand((CategorySection section) => [
              _sectionHeader(
                section.category?.label(context.l10n) ??
                    context.l10n.categoryUncategorized,
                icon:
                    section.category?.icon ?? PhosphorIconsRegular.shoppingCart,
              ),
              ...section.tasks.map(_buildSlidable),
            ])
        .toList();
  }

  List<Widget> _buildCompletedSection() {
    final List<Task> completed = _completedTasks;
    if (completed.isEmpty) {
      return const [];
    }
    return [
      _sectionHeader(context.l10n.sectionCompletedTasks),
      ...completed.map(_buildSlidable),
    ];
  }

  Widget _buildChoreSummary() {
    final int? ownId = MemberDirectory().ownUserId;
    final List<Task> mine =
        _openTasks.where((task) => task.assigneeId == ownId).toList();
    if (list.kind != TaskListKind.chores || mine.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        child: ListTile(
          titleTextStyle: SheetText.of(context).body,
          subtitleTextStyle: SheetText.of(context).hint,
          leading: const Icon(PhosphorIconsRegular.broom),
          title: Text(context.l10n.choresYourTurn(mine.length)),
          subtitle: Text(mine.map((task) => task.title).join(', ')),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return Skeletonizer(
        effect: ShimmerEffect(
          baseColor: Theme.of(context).canvasColor,
          duration: const Duration(seconds: 3),
        ),
        child: const SkeletonCard(),
      );
    }
    if (_visibleTasks.isEmpty) {
      return EmptyStateWidget(
        icon: list.kind.icon,
        title: context.l10n.taskListEmptyTitle,
        message: context.l10n.taskListEmptyMessage,
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        _buildChoreSummary(),
        ..._buildOpenSection(),
        ..._buildCompletedSection(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(list.kind.icon, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                list.name,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).primaryTextTheme.titleMedium,
              ),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
            color: Theme.of(context).primaryIconTheme.color,
          ),
        ),
        actions: [
          const GroupContextSwitcher(),
          if (_canEdit) _buildListMenu(),
        ],
      ),
      floatingActionButton: _canEdit
          ? FloatingActionButton(
              onPressed: _createWithDetails,
              tooltip: context.l10n.taskNew,
              child: const Icon(Icons.add),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _getTasksForList,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildListMenu() {
    return PopupMenuButton<_ListAction>(
      icon: const Icon(PhosphorIconsRegular.dotsThreeVertical),
      onSelected: _onListAction,
      itemBuilder: (BuildContext menuContext) => [
        PopupMenuItem(
          value: _ListAction.clearCompleted,
          enabled: _completedTasks.any((task) => !task.recurrence.repeats),
          child: ListTile(
            titleTextStyle: SheetText.of(context).body,
            subtitleTextStyle: SheetText.of(context).hint,
            leading: const Icon(PhosphorIconsRegular.broom),
            title: Text(context.l10n.tasksClearCompleted),
          ),
        ),
        if (_isOwnList)
          PopupMenuItem(
            value: _ListAction.changeKind,
            child: ListTile(
              titleTextStyle: SheetText.of(context).body,
              subtitleTextStyle: SheetText.of(context).hint,
              leading: Icon(list.kind.icon),
              title: Text(context.l10n.listKindChange),
            ),
          ),
      ],
    );
  }
}
