import 'package:ticktrack/enum/privacy_mode_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';

class CreateTaskListDto {
  String name;
  PrivacyMode? privacyMode;
  int? groupId;
  TaskListKind kind;

  CreateTaskListDto({
    required this.name,
    this.privacyMode,
    this.kind = TaskListKind.standard,
    this.groupId,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'privacyMode': privacyMode,
      if (groupId != null) 'groupId': groupId,
      'kind': kind.toJson(),
    };
  }
}
