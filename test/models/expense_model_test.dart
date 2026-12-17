import 'package:flutter_test/flutter_test.dart';
import 'package:ticktrack/models/expense/expense_balance_model.dart';
import 'package:ticktrack/models/expense/expense_model.dart';

void main() {
  final Expense expense = Expense.fromJson({
    'id': 1,
    'title': 'Groceries',
    'amountCents': 1001,
    'currency': 'EUR',
    'spentOn': '2026-12-02',
    'isSettlement': false,
    'groupId': 4,
    'paidById': 7,
    'userId': 8,
    'shares': [
      {'userId': 7, 'amountCents': 334},
      {'userId': 8, 'amountCents': 334},
      {'userId': 9, 'amountCents': 333},
    ],
  });

  test('parses shares and the spending date', () {
    expect(expense.shares, hasLength(3));
    expect(expense.spentOn, DateTime(2026, 12, 2));
    expect(expense.shareOf(9), 333);
    expect(expense.shareOf(42), 0);
  });

  test('only the author or the payer may edit', () {
    expect(expense.canBeEditedBy(7), isTrue);
    expect(expense.canBeEditedBy(8), isTrue);
    expect(expense.canBeEditedBy(9), isFalse);
    expect(expense.canBeEditedBy(null), isFalse);
  });

  test('balance lookup defaults to zero for unknown members', () {
    final ExpenseBalance balance = ExpenseBalance.fromJson({
      'currency': 'EUR',
      'members': [
        {'userId': 7, 'paidCents': 1001, 'owedCents': 334, 'balanceCents': 667},
        {'userId': 8, 'paidCents': 0, 'owedCents': 334, 'balanceCents': -334},
      ],
      'transfers': [
        {'fromUserId': 8, 'toUserId': 7, 'amountCents': 334},
      ],
    });
    expect(balance.balanceOf(7), 667);
    expect(balance.balanceOf(99), 0);
    expect(balance.balanceOf(null), 0);
    expect(balance.transfers.single.amountCents, 334);
  });
}
