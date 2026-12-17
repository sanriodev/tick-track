import 'package:ticktrack/models/calendar/calendar_event_model.dart';
import 'package:ticktrack/models/note/note_api_model.dart';
import 'package:ticktrack/models/task/task_api_model.dart';
import 'package:ticktrack/models/tasklist/task_list_api_model.dart';

class SearchResult {
  final String query;
  final List<Note> notes;
  final List<TaskList> taskLists;
  final List<Task> tasks;
  final List<CalendarEvent> events;

  SearchResult({
    required this.query,
    required this.notes,
    required this.taskLists,
    required this.tasks,
    required this.events,
  });

  bool get isEmpty =>
      notes.isEmpty && taskLists.isEmpty && tasks.isEmpty && events.isEmpty;

  static List<T> _parseList<T>(
    dynamic json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return (json as List<dynamic>? ?? [])
        .map((entry) => fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      query: json['query'] as String? ?? '',
      notes: _parseList(json['notes'], Note.fromJson),
      taskLists: _parseList(json['taskLists'], TaskList.fromJson),
      tasks: _parseList(json['tasks'], Task.fromJson),
      events: _parseList(json['events'], CalendarEvent.fromJson),
    );
  }
}
