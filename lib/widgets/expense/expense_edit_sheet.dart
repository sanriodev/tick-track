import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/expense/dto/save_expense_dto.dart';
import 'package:ticktrack/models/expense/expense_model.dart';
import 'package:ticktrack/ui/theme.dart';
import 'package:ticktrack/util/date_only.dart';
import 'package:ticktrack/util/money.dart';
import 'package:ticktrack/widgets/user_avatar_widget.dart';
import 'package:blvckleg_dart_core/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

Future<SaveExpenseDto?> showExpenseEditSheet(
  BuildContext context, {
  required int groupId,
  required List<User> members,
  required int ownUserId,
  Expense? expense,
}) {
  return showModalBottomSheet<SaveExpenseDto>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: bottomSheetShape,
    builder: (BuildContext sheetContext) => _ExpenseEditSheet(
      groupId: groupId,
      members: members,
      ownUserId: ownUserId,
      expense: expense,
    ),
  );
}

class _ExpenseEditSheet extends StatefulWidget {
  final int groupId;
  final List<User> members;
  final int ownUserId;
  final Expense? expense;

  const _ExpenseEditSheet({
    required this.groupId,
    required this.members,
    required this.ownUserId,
    this.expense,
  });

  @override
  State<_ExpenseEditSheet> createState() => _ExpenseEditSheetState();
}

class _ExpenseEditSheetState extends State<_ExpenseEditSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late DateTime _spentOn;
  late int _paidById;
  late Set<int> _participantIds;

  @override
  void initState() {
    super.initState();
    final Expense? expense = widget.expense;
    _titleController = TextEditingController(text: expense?.title ?? '');
    _amountController = TextEditingController(
      text: expense != null ? centsToInput(expense.amountCents) : '',
    );
    _spentOn = expense?.spentOn ?? today();
    _paidById = expense?.paidById ?? widget.ownUserId;
    _participantIds = expense != null
        ? expense.shares.map((share) => share.userId).whereType<int>().toSet()
        : widget.members.map((member) => member.id).toSet();
    _amountController.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    setState(() {});
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _spentOn,
      firstDate: DateTime(_spentOn.year - 2),
      lastDate: today(),
    );
    if (picked != null) {
      setState(() => _spentOn = picked);
    }
  }

  void _toggleParticipant(int memberId) {
    setState(() {
      if (!_participantIds.remove(memberId)) {
        _participantIds.add(memberId);
      }
    });
  }

  String? _validationMessage(AppLocalizations l10n, int? amountCents) {
    if (_titleController.text.trim().isEmpty) {
      return l10n.titleRequired;
    }
    if (amountCents == null) {
      return l10n.expenseAmountInvalid;
    }
    if (_participantIds.isEmpty) {
      return l10n.expenseParticipantsRequired;
    }
    return null;
  }

  void _submit() {
    final AppLocalizations l10n = context.l10n;
    final int? amountCents = parseAmountToCents(_amountController.text);
    final String? problem = _validationMessage(l10n, amountCents);
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    Navigator.of(context).pop(SaveExpenseDto(
      id: widget.expense?.id,
      groupId: widget.groupId,
      title: _titleController.text.trim(),
      amountCents: amountCents!,
      spentOn: _spentOn,
      paidById: _paidById,
      participantIds: _participantIds.toList(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.expense == null ? l10n.expenseNew : l10n.expenseEdit,
              style: theme.primaryTextTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              autofocus: widget.expense == null,
              textCapitalization: TextCapitalization.sentences,
              style: theme.primaryTextTheme.bodySmall,
              decoration: InputDecoration(
                labelText: l10n.expenseTitle,
                hintText: l10n.expenseTitleHint,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
              ],
              style: theme.primaryTextTheme.bodySmall,
              decoration: InputDecoration(
                labelText: l10n.expenseAmount,
                suffixText: NumberFormat.simpleCurrency(
                  locale: locale,
                  name: 'EUR',
                ).currencySymbol,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(PhosphorIconsRegular.calendarCheck, size: 18),
              label: Text(DateFormat.yMMMEd(locale).format(_spentOn)),
            ),
            _sectionLabel(l10n.expensePaidBy),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.members
                  .map((User member) => ChoiceChip(
                        avatar: UserAvatarWidget(
                          userId: member.id,
                          username: member.username,
                          radius: 10,
                        ),
                        label: Text(member.username),
                        selected: _paidById == member.id,
                        onSelected: (_) =>
                            setState(() => _paidById = member.id),
                      ))
                  .toList(),
            ),
            _sectionLabel(l10n.expenseSplitBetween),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.members
                  .map((User member) => FilterChip(
                        label: Text(member.username),
                        selected: _participantIds.contains(member.id),
                        onSelected: (_) => _toggleParticipant(member.id),
                      ))
                  .toList(),
            ),
            _buildSharePreview(l10n, locale),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel,
                      style: theme.primaryTextTheme.titleSmall),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submit,
                  child: Text(
                    widget.expense == null ? l10n.create : l10n.save,
                    style: theme.primaryTextTheme.titleSmall?.copyWith(
                      color: theme.brightness == Brightness.light
                          ? Colors.white
                          : Colors.grey[900],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSharePreview(AppLocalizations l10n, String locale) {
    final int? amountCents = parseAmountToCents(_amountController.text);
    if (amountCents == null || _participantIds.isEmpty) {
      return const SizedBox.shrink();
    }
    final int perPerson = (amountCents / _participantIds.length).round();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        l10n.expenseSharePreview(formatCents(perPerson, 'EUR', locale)),
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: Colors.grey),
      ),
    );
  }
}
