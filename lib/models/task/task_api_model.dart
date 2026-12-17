import 'package:ticktrack/enum/task_recurrence_enum.dart';
import 'package:ticktrack/models/tasklist/task_list_api_model.dart';
import 'package:ticktrack/util/date_only.dart';

class Task {
  int id;
  String title;
  String? content;
  bool isDone;
  TaskList? taskList;
  int? taskListId;
  int? assigneeId;
  DateTime? dueDate;
  TaskRecurrence recurrence;
  List<int> rotationMemberIds;
  int? position;
  String? category;
  DateTime? completedAt;
  int? completedById;
  int? createdById;

  Task({
    required this.id,
    required this.title,
    required this.isDone,
    this.taskList,
    this.taskListId,
    this.content,
    this.assigneeId,
    this.dueDate,
    this.recurrence = TaskRecurrence.none,
    this.rotationMemberIds = const [],
    this.position,
    this.category,
    this.completedAt,
    this.completedById,
    this.createdById,
  });

  bool get isOverdue =>
      !isDone && dueDate != null && daysFromToday(dueDate!) < 0;

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      title: json['title'] as String,
      content: json['content'] as String?,
      isDone: json['isDone'] as bool,
      taskList: json['taskList'] != null
          ? TaskList.fromJson(json['taskList'] as Map<String, dynamic>)
          : null,
      taskListId: json['taskListId'] as int?,
      assigneeId: json['assigneeId'] as int?,
      dueDate: parseIsoDate(json['dueDate']),
      recurrence: TaskRecurrence.fromJson(json['recurrence']),
      rotationMemberIds: (json['rotationMemberIds'] as List<dynamic>?)
              ?.map((id) => id as int)
              .toList() ??
          const [],
      position: json['position'] as int?,
      category: json['category'] as String?,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String).toLocal()
          : null,
      completedById: json['completedById'] as int?,
      createdById: json['createdById'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'isDone': isDone,
      'taskList': taskList?.toJson(),
      'taskListId': taskListId,
      'assigneeId': assigneeId,
      'dueDate': dueDate != null ? toIsoDate(dueDate!) : null,
      'recurrence': recurrence.toJson(),
      'rotationMemberIds': rotationMemberIds.isEmpty ? null : rotationMemberIds,
      'position': position,
      'category': category,
      'completedAt': completedAt?.toUtc().toIso8601String(),
      'completedById': completedById,
      'createdById': createdById,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'isDone': isDone,
      'assigneeId': assigneeId,
      'dueDate': dueDate != null ? toIsoDate(dueDate!) : null,
      'recurrence': recurrence.toJson(),
      'rotationMemberIds': rotationMemberIds.isEmpty ? null : rotationMemberIds,
      'category': category,
    };
  }
}
