import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/expense/expense_balance_model.dart';
import 'package:ticktrack/state/member_directory.dart';
import 'package:ticktrack/util/money.dart';
import 'package:ticktrack/widgets/user_avatar_widget.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class ExpenseBalanceCard extends StatelessWidget {
  final ExpenseBalance balance;
  final int groupId;
  final int? ownUserId;
  final ValueChanged<SuggestedTransfer> onSettle;

  const ExpenseBalanceCard({
    super.key,
    required this.balance,
    required this.groupId,
    required this.ownUserId,
    required this.onSettle,
  });

  Color _colorFor(int cents) {
    if (cents > 0) {
      return Colors.green.shade600;
    }
    if (cents < 0) {
      return Colors.red.shade400;
    }
    return Colors.grey;
  }

  String _ownBalanceLabel(AppLocalizations l10n, int cents, String amount) {
    if (cents > 0) {
      return l10n.expenseYouGetBack(amount);
    }
    if (cents < 0) {
      return l10n.expenseYouOwe(amount);
    }
    return l10n.expenseAllSettled;
  }

  String _nameOf(int userId) {
    return MemberDirectory().usernameOf(userId, groupId) ?? '?';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final int ownCents = balance.balanceOf(ownUserId);
    final String ownAmount =
        formatCents(ownCents.abs(), balance.currency, locale);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.expenseYourBalance, style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(
              _ownBalanceLabel(l10n, ownCents, ownAmount),
              style: theme.textTheme.titleLarge?.copyWith(
                color: _colorFor(ownCents),
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            ...balance.members.map(
              (MemberBalance member) => _buildMemberRow(theme, member, locale),
            ),
            if (balance.transfers.isNotEmpty) ...[
              const Divider(height: 24),
              Text(l10n.expenseHowToSettle,
                  style: theme.textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              ...balance.transfers.map((SuggestedTransfer transfer) =>
                  _buildTransferRow(context, transfer, locale)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMemberRow(ThemeData theme, MemberBalance member, String locale) {
    final String name = _nameOf(member.userId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          UserAvatarWidget(userId: member.userId, username: name, radius: 12),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: theme.textTheme.bodyMedium)),
          Text(
            formatCents(member.balanceCents, balance.currency, locale),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: _colorFor(member.balanceCents),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferRow(
    BuildContext context,
    SuggestedTransfer transfer,
    String locale,
  ) {
    final bool involvesMe =
        transfer.fromUserId == ownUserId || transfer.toUserId == ownUserId;
    return Row(
      children: [
        const Icon(PhosphorIconsRegular.arrowRight, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(context.l10n.expenseTransfer(
            _nameOf(transfer.fromUserId),
            _nameOf(transfer.toUserId),
            formatCents(transfer.amountCents, balance.currency, locale),
          )),
        ),
        if (involvesMe)
          TextButton(
            onPressed: () => onSettle(transfer),
            child: Text(context.l10n.expenseSettle),
          ),
      ],
    );
  }
}
