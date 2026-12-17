import 'package:flutter/material.dart';

class TaskMetaChip extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String label;
  final Color? color;

  const TaskMetaChip({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color foreground = color ??
        theme.primaryTextTheme.titleSmall?.color?.withValues(alpha: 0.75) ??
        Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) leading!,
          if (leading == null && icon != null)
            Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
