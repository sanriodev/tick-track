import 'package:ticktrack/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

enum TaskListKind {
  standard,
  shopping,
  chores;

  String toJson() => name;

  static TaskListKind fromJson(dynamic json) {
    if (json is String) {
      for (final value in TaskListKind.values) {
        if (value.name == json) {
          return value;
        }
      }
    }
    return TaskListKind.standard;
  }

  String label(AppLocalizations l10n) => switch (this) {
        TaskListKind.standard => l10n.listKindStandard,
        TaskListKind.shopping => l10n.listKindShopping,
        TaskListKind.chores => l10n.listKindChores,
      };

  String description(AppLocalizations l10n) => switch (this) {
        TaskListKind.standard => l10n.listKindStandardDescription,
        TaskListKind.shopping => l10n.listKindShoppingDescription,
        TaskListKind.chores => l10n.listKindChoresDescription,
      };

  IconData get icon => switch (this) {
        TaskListKind.standard => PhosphorIconsRegular.listChecks,
        TaskListKind.shopping => PhosphorIconsRegular.shoppingCart,
        TaskListKind.chores => PhosphorIconsRegular.broom,
      };
}
