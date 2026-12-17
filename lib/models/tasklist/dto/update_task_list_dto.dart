import 'package:ticktrack/enum/privacy_mode_enum.dart';
import 'package:ticktrack/enum/task_list_kind_enum.dart';

class UpdateTaskListDto {
  int id;
  String? name;
  PrivacyMode? privacyMode;
  TaskListKind? kind;

  UpdateTaskListDto({
    required this.id,
    this.name,
    this.privacyMode,
    this.kind,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'privacyMode': privacyMode,
      if (kind != null) 'kind': kind!.toJson(),
    };
  }
}
