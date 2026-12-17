import 'package:flutter/material.dart';

class SheetText {
  final ThemeData theme;

  const SheetText(this.theme);

  factory SheetText.of(BuildContext context) => SheetText(Theme.of(context));

  TextStyle? get heading =>
      theme.primaryTextTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);

  TextStyle? get sectionLabel => theme.primaryTextTheme.displayMedium
      ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.4);

  TextStyle? get body => theme.primaryTextTheme.bodySmall;

  TextStyle? get hint => theme.primaryTextTheme.displayMedium?.copyWith(
        color:
            theme.primaryTextTheme.displayMedium?.color?.withValues(alpha: 0.7),
      );

  TextStyle? get button => theme.primaryTextTheme.titleSmall;

  TextStyle? get primaryButton => theme.primaryTextTheme.titleSmall?.copyWith(
        color: theme.brightness == Brightness.light
            ? Colors.white
            : Colors.grey[900],
      );

  InputDecoration field(String label, {String? hint, String? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: body,
      hintText: hint,
      hintStyle: this.hint,
      suffixText: suffix,
      suffixStyle: body,
      isDense: true,
    );
  }
}
