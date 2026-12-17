import 'package:ticktrack/l10n/l10n.dart';

enum TaskRecurrence {
  none,
  daily,
  weekly,
  biweekly,
  monthly;

  String toJson() => name;

  static TaskRecurrence fromJson(dynamic json) {
    if (json is String) {
      for (final value in TaskRecurrence.values) {
        if (value.name == json) {
          return value;
        }
      }
    }
    return TaskRecurrence.none;
  }

  String label(AppLocalizations l10n) => switch (this) {
        TaskRecurrence.none => l10n.recurrenceNone,
        TaskRecurrence.daily => l10n.recurrenceDaily,
        TaskRecurrence.weekly => l10n.recurrenceWeekly,
        TaskRecurrence.biweekly => l10n.recurrenceBiweekly,
        TaskRecurrence.monthly => l10n.recurrenceMonthly,
      };

  bool get repeats => this != TaskRecurrence.none;
}
