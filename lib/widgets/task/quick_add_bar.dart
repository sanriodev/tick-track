import 'package:ticktrack/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class QuickAddBar extends StatefulWidget {
  final String hint;
  final List<String> suggestions;
  final Future<void> Function(String title) onAdd;
  final VoidCallback onOpenDetails;

  const QuickAddBar({
    super.key,
    required this.hint,
    required this.onAdd,
    required this.onOpenDetails,
    this.suggestions = const [],
  });

  @override
  State<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends State<QuickAddBar> {
  static const int _maxVisibleSuggestions = 8;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  List<String> get _matchingSuggestions {
    final String typed = _controller.text.trim().toLowerCase();
    return widget.suggestions
        .where((suggestion) =>
            typed.isEmpty || suggestion.toLowerCase().contains(typed))
        .where((suggestion) => suggestion.toLowerCase() != typed)
        .take(_maxVisibleSuggestions)
        .toList();
  }

  Future<void> _add(String rawTitle) async {
    final String title = rawTitle.trim();
    if (title.isEmpty || _isSubmitting) {
      return;
    }
    setState(() => _isSubmitting = true);
    _controller.clear();
    try {
      await widget.onAdd(title);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _focusNode.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> suggestions =
        _focusNode.hasFocus ? _matchingSuggestions : const [];
    return Material(
      color: theme.scaffoldBackgroundColor,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (suggestions.isNotEmpty) _buildSuggestions(suggestions),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      textInputAction: TextInputAction.send,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: _add,
                      onTap: () => setState(() {}),
                      style: theme.primaryTextTheme.bodySmall,
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        isDense: true,
                        prefixIcon: const Icon(PhosphorIconsRegular.plus),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.taskMoreOptions,
                    onPressed: widget.onOpenDetails,
                    icon: const Icon(PhosphorIconsRegular.slidersHorizontal),
                  ),
                  IconButton.filled(
                    tooltip: context.l10n.add,
                    onPressed: _isSubmitting ? null : () => _add(_controller.text),
                    icon: const Icon(PhosphorIconsRegular.paperPlaneRight),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestions(List<String> suggestions) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (BuildContext context, int index) => ActionChip(
          avatar: const Icon(PhosphorIconsRegular.arrowCounterClockwise,
              size: 14),
          label: Text(suggestions[index]),
          onPressed: () => _add(suggestions[index]),
        ),
      ),
    );
  }
}
