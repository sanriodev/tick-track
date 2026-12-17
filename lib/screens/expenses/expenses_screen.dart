// ignore_for_file: use_build_context_synchronously

import 'package:ticktrack/backend/service/backend_service.dart';
import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/expense/dto/save_expense_dto.dart';
import 'package:ticktrack/models/expense/expense_balance_model.dart';
import 'package:ticktrack/models/expense/expense_model.dart';
import 'package:ticktrack/state/cache_store.dart';
import 'package:ticktrack/state/group_context.dart';
import 'package:ticktrack/state/member_directory.dart';
import 'package:ticktrack/util/haptics.dart';
import 'package:ticktrack/util/helpers.dart';
import 'package:ticktrack/util/money.dart';
import 'package:ticktrack/widgets/empty_state_widget.dart';
import 'package:ticktrack/widgets/expense/expense_balance_card.dart';
import 'package:ticktrack/widgets/expense/expense_edit_sheet.dart';
import 'package:ticktrack/widgets/group/group_context_switcher.dart';
import 'package:blvckleg_dart_core/models/user/user_model.dart';
import 'package:ticktrack/ui/sheet_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Expense> _expenses = [];
  ExpenseBalance? _balance;
  List<User> _members = [];
  bool _isLoading = true;

  int? get _groupId => GroupContext().activeGroup?.id;
  int? get _ownUserId => MemberDirectory().ownUserId;

  @override
  void initState() {
    super.initState();
    GroupContext().addListener(_onGroupContextChanged);
    _load();
  }

  @override
  void dispose() {
    GroupContext().removeListener(_onGroupContextChanged);
    super.dispose();
  }

  void _onGroupContextChanged() {
    if (mounted) {
      _load();
    }
  }

  void _showCached(int groupId) {
    final cachedExpenses =
        CacheStore().readList(CacheKey.expenses(groupId), Expense.fromJson);
    final cachedBalance = CacheStore()
        .readItem(CacheKey.expenseBalance(groupId), ExpenseBalance.fromJson);
    if (cachedExpenses == null) {
      return;
    }
    setState(() {
      _expenses = cachedExpenses.items;
      _balance = cachedBalance?.item;
      _members = MemberDirectory().cachedMembersOf(groupId);
      _isLoading = false;
    });
  }

  Future<void> _load() async {
    final int? groupId = _groupId;
    if (groupId == null) {
      setState(() => _isLoading = false);
      return;
    }
    _showCached(groupId);
    try {
      final results = await Future.wait([
        Backend().getExpenses(groupId),
        Backend().getExpenseBalance(groupId),
        MemberDirectory().membersOf(groupId),
      ]);
      final List<Expense> expenses = results[0] as List<Expense>;
      final ExpenseBalance balance = results[1] as ExpenseBalance;
      await CacheStore().writeList(CacheKey.expenses(groupId), expenses);
      await CacheStore().writeItem(CacheKey.expenseBalance(groupId), balance);
      if (!mounted) {
        return;
      }
      setState(() {
        _expenses = expenses;
        _balance = balance;
        _members = results[2] as List<User>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      await showBackendError(context, e, context.l10n.loadFailed,
          alertWhenOffline: false);
    }
  }

  Future<void> _openEditor({Expense? expense}) async {
    final int? groupId = _groupId;
    final int? ownUserId = _ownUserId;
    if (groupId == null || ownUserId == null) {
      return;
    }
    final SaveExpenseDto? dto = await showExpenseEditSheet(
      context,
      groupId: groupId,
      members: _members,
      ownUserId: ownUserId,
      expense: expense,
    );
    if (dto == null) {
      return;
    }
    try {
      Haptics.tap();
      await Backend().saveExpense(dto);
      await _load();
    } catch (e) {
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  Future<void> _delete(Expense expense) async {
    final bool confirmed = await _confirm(
      context.l10n.expenseDeleteTitle,
      context.l10n.expenseDeleteMessage(expense.title),
    );
    if (!confirmed) {
      return;
    }
    try {
      Haptics.warning();
      await Backend().deleteExpense(expense.id);
      await _load();
    } catch (e) {
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  Future<void> _settle(SuggestedTransfer transfer) async {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final String amount = formatCents(
      transfer.amountCents,
      _balance?.currency ?? 'EUR',
      locale,
    );
    final bool confirmed = await _confirm(
      context.l10n.expenseSettleTitle,
      context.l10n.expenseSettleMessage(
        MemberDirectory().usernameOf(transfer.fromUserId, _groupId) ?? '?',
        MemberDirectory().usernameOf(transfer.toUserId, _groupId) ?? '?',
        amount,
      ),
    );
    if (!confirmed || _groupId == null) {
      return;
    }
    try {
      await Backend().settleUp(
        groupId: _groupId!,
        fromUserId: transfer.fromUserId,
        toUserId: transfer.toUserId,
        amountCents: transfer.amountCents,
      );
      await _load();
    } catch (e) {
      await showBackendError(context, e, context.l10n.actionFailed);
    }
  }

  Future<bool> _confirm(String title, String message) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        titleTextStyle: SheetText.of(context).heading,
        contentTextStyle: SheetText.of(context).body,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Widget _buildExpenseTile(Expense expense, String locale) {
    final ThemeData theme = Theme.of(context);
    final String payer =
        MemberDirectory().usernameOf(expense.paidById, _groupId) ??
            context.l10n.expenseFormerMember;
    final int ownShare = _ownUserId != null ? expense.shareOf(_ownUserId!) : 0;
    final bool editable = expense.canBeEditedBy(_ownUserId);
    final String subtitle = expense.isSettlement
        ? context.l10n.expenseSettlementSubtitle(
            payer,
            MemberDirectory()
                    .usernameOf(expense.shares.firstOrNull?.userId, _groupId) ??
                context.l10n.expenseFormerMember,
          )
        : context.l10n.expensePaidBySubtitle(
            payer,
            DateFormat.MMMd(locale).format(expense.spentOn),
          );
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        titleTextStyle: SheetText.of(context).body,
        subtitleTextStyle: SheetText.of(context).hint,
        onTap: editable && !expense.isSettlement
            ? () => _openEditor(expense: expense)
            : null,
        onLongPress: editable ? () => _delete(expense) : null,
        leading: CircleAvatar(
          backgroundColor: theme.primaryColor.withValues(alpha: 0.12),
          child: Icon(
            expense.isSettlement
                ? PhosphorIconsRegular.handCoins
                : PhosphorIconsRegular.receipt,
            color: theme.primaryColor,
          ),
        ),
        title: Text(expense.title),
        subtitle: Text(subtitle),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatCents(expense.amountCents, expense.currency, locale),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (!expense.isSettlement && ownShare > 0)
              Text(
                context.l10n.expenseYourShare(
                  formatCents(ownShare, expense.currency, locale),
                ),
                style: theme.textTheme.labelSmall,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_groupId == null) {
      return EmptyStateWidget(
        icon: PhosphorIconsRegular.wallet,
        title: context.l10n.expenseNoGroupTitle,
        message: context.l10n.expenseNoGroupMessage,
      );
    }
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        if (_balance != null)
          ExpenseBalanceCard(
            balance: _balance!,
            groupId: _groupId!,
            ownUserId: _ownUserId,
            onSettle: _settle,
          ),
        const SizedBox(height: 16),
        if (_expenses.isEmpty)
          EmptyStateWidget(
            icon: PhosphorIconsRegular.receipt,
            title: context.l10n.expenseEmptyTitle,
            message: context.l10n.expenseEmptyMessage,
          )
        else ...[
          Text(context.l10n.expenseHistory,
              style: Theme.of(context).primaryTextTheme.displayLarge),
          const SizedBox(height: 8),
          ..._expenses.map((expense) => _buildExpenseTile(expense, locale)),
          Text(
            context.l10n.expenseLongPressHint,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.expenses,
            style: Theme.of(context).primaryTextTheme.titleMedium),
        centerTitle: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: const [GroupContextSwitcher()],
      ),
      floatingActionButton: _groupId == null
          ? null
          : FloatingActionButton(
              tooltip: context.l10n.expenseNew,
              onPressed: () => _openEditor(),
              child: const Icon(Icons.add),
            ),
      body: RefreshIndicator(onRefresh: _load, child: _buildBody()),
    );
  }
}
