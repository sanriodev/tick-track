import 'package:ticktrack/enum/task_recurrence_enum.dart';
import 'package:ticktrack/util/date_only.dart';

class CreateTaskDto {
  String title;
  String? content;
  int taskListId;
  int? assigneeId;
  DateTime? dueDate;
  TaskRecurrence recurrence;
  List<int> rotationMemberIds;
  String? category;

  CreateTaskDto({
    required this.title,
    required this.taskListId,
    this.content,
    this.assigneeId,
    this.dueDate,
    this.recurrence = TaskRecurrence.none,
    this.rotationMemberIds = const [],
    this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'taskListId': taskListId,
      if (assigneeId != null) 'assigneeId': assigneeId,
      if (dueDate != null) 'dueDate': toIsoDate(dueDate!),
      if (recurrence.repeats) 'recurrence': recurrence.toJson(),
      if (rotationMemberIds.isNotEmpty) 'rotationMemberIds': rotationMemberIds,
      if (category != null) 'category': category,
    };
  }
}
