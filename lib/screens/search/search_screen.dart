import 'dart:async';

import 'package:ticktrack/backend/service/backend_service.dart';
import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/calendar/calendar_event_model.dart';
import 'package:ticktrack/models/note/note_api_model.dart';
import 'package:ticktrack/models/search/search_result_model.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/models/tasklist/task_list_api_model.dart';
import 'package:ticktrack/screens/calendar/calendar_screen.dart';
import 'package:ticktrack/state/group_context.dart';
import 'package:ticktrack/util/helpers.dart';
import 'package:ticktrack/widgets/empty_state_widget.dart';
import 'package:ticktrack/ui/sheet_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const int _minimumQueryLength = 2;
  static const Duration _debounce = Duration(milliseconds: 350);

  final TextEditingController _queryController = TextEditingController();
  Timer? _debounceTimer;
  SearchResult? _result;
  bool _isSearching = false;
  int _latestRequest = 0;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().length < _minimumQueryLength) {
      setState(() {
        _result = null;
        _isSearching = false;
      });
      return;
    }
    _debounceTimer = Timer(_debounce, () => _search(query.trim()));
  }

  Future<void> _search(String query) async {
    final int request = ++_latestRequest;
    setState(() => _isSearching = true);
    try {
      final SearchResult result = await Backend()
          .search(query, groupId: GroupContext().activeGroup?.id);
      if (mounted && request == _latestRequest) {
        setState(() {
          _result = result;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSearching = false);
        await showBackendError(context, e, context.l10n.searchFailed);
      }
    }
  }

  Future<void> _openTaskList(TaskList? taskList) async {
    if (taskList == null) {
      return;
    }
    await navigateToRoute(context, 'tasks', extra: taskList, backEnabled: true);
  }

  Future<void> _openNote(Note note) async {
    await navigateToRoute(context, 'notes-edit',
        extra: note.id, backEnabled: true);
  }

  Future<void> _openEvent(CalendarEvent event) async {
    await navigateToRoute(
      context,
      'calendar-event-edit',
      extra: CalendarEditorArgs(event: event, day: event.startAt),
      backEnabled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        titleSpacing: 0,
        title: TextField(
          controller: _queryController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onQueryChanged,
          onSubmitted: (String query) => _search(query.trim()),
          decoration: InputDecoration(
            hintText: context.l10n.searchHint(
              GroupContext().activeGroup?.name ?? context.l10n.personalSpace,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
        actions: [
          if (_queryController.text.isNotEmpty)
            IconButton(
              tooltip: context.l10n.searchClear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _queryController.clear();
                _onQueryChanged('');
              },
            ),
        ],
        bottom: _isSearching
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final SearchResult? result = _result;
    if (result == null) {
      return EmptyStateWidget(
        icon: PhosphorIconsRegular.magnifyingGlass,
        title: context.l10n.searchStartTitle,
        message: context.l10n.searchStartMessage,
      );
    }
    if (result.isEmpty) {
      return EmptyStateWidget(
        icon: PhosphorIconsRegular.magnifyingGlass,
        title: context.l10n.searchNoResultsTitle,
        message: context.l10n.searchNoResultsMessage(result.query),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ..._section(
            context.l10n.taskLists, result.taskLists.map(_taskListTile)),
        ..._section(context.l10n.searchTasks, result.tasks.map(_taskTile)),
        ..._section(context.l10n.notes, result.notes.map(_noteTile)),
        ..._section(context.l10n.navCalendar, result.events.map(_eventTile)),
      ],
    );
  }

  List<Widget> _section(String label, Iterable<Widget> tiles) {
    if (tiles.isEmpty) {
      return const [];
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child:
            Text(label, style: Theme.of(context).primaryTextTheme.displayLarge),
      ),
      ...tiles,
    ];
  }

  Widget _taskListTile(TaskList taskList) {
    return ListTile(
      titleTextStyle: SheetText.of(context).body,
      subtitleTextStyle: SheetText.of(context).hint,
      leading: Icon(taskList.kind.icon),
      title: Text(taskList.name),
      subtitle: Text(context.l10n.taskListProgress(
        taskList.tasks.where((task) => task.isDone).length,
        taskList.tasks.length,
      )),
      onTap: () => _openTaskList(taskList),
    );
  }

  Widget _taskTile(Task task) {
    return ListTile(
      titleTextStyle: SheetText.of(context).body,
      subtitleTextStyle: SheetText.of(context).hint,
      leading: Icon(task.isDone
          ? PhosphorIconsRegular.checkSquare
          : PhosphorIconsRegular.square),
      title: Text(
        task.title,
        style: task.isDone
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(task.taskList?.name ?? ''),
      onTap: () => _openTaskList(task.taskList),
    );
  }

  Widget _noteTile(Note note) {
    return ListTile(
      titleTextStyle: SheetText.of(context).body,
      subtitleTextStyle: SheetText.of(context).hint,
      leading: const Icon(PhosphorIconsRegular.note),
      title: Text(note.title),
      subtitle: Text(
        note.content?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => _openNote(note),
    );
  }

  Widget _eventTile(CalendarEvent event) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return ListTile(
      titleTextStyle: SheetText.of(context).body,
      subtitleTextStyle: SheetText.of(context).hint,
      leading: const Icon(PhosphorIconsRegular.calendarBlank),
      title: Text(event.title),
      subtitle: Text(DateFormat.yMMMEd(locale).format(event.startAt)),
      onTap: () => _openEvent(event),
    );
  }
}
