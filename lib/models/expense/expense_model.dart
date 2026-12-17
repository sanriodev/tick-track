import 'package:ticktrack/util/date_only.dart';

class ExpenseShare {
  final int? userId;
  final int amountCents;

  ExpenseShare({required this.userId, required this.amountCents});

  factory ExpenseShare.fromJson(Map<String, dynamic> json) {
    return ExpenseShare(
      userId: json['userId'] as int?,
      amountCents: json['amountCents'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'userId': userId, 'amountCents': amountCents};
  }
}

class Expense {
  final int id;
  final String title;
  final int amountCents;
  final String currency;
  final DateTime spentOn;
  final bool isSettlement;
  final int groupId;
  final int? paidById;
  final int? userId;
  final List<ExpenseShare> shares;

  Expense({
    required this.id,
    required this.title,
    required this.amountCents,
    required this.currency,
    required this.spentOn,
    required this.isSettlement,
    required this.groupId,
    required this.shares,
    this.paidById,
    this.userId,
  });

  int shareOf(int userId) {
    return shares
        .where((share) => share.userId == userId)
        .fold(0, (sum, share) => sum + share.amountCents);
  }

  bool canBeEditedBy(int? userId) {
    return userId != null && (userId == this.userId || userId == paidById);
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as int,
      title: json['title'] as String,
      amountCents: json['amountCents'] as int,
      currency: json['currency'] as String? ?? 'EUR',
      spentOn: parseIsoDate(json['spentOn']) ?? today(),
      isSettlement: json['isSettlement'] as bool? ?? false,
      groupId: json['groupId'] as int,
      paidById: json['paidById'] as int?,
      userId: json['userId'] as int?,
      shares: (json['shares'] as List<dynamic>? ?? [])
          .map((share) => ExpenseShare.fromJson(share as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amountCents': amountCents,
      'currency': currency,
      'spentOn': toIsoDate(spentOn),
      'isSettlement': isSettlement,
      'groupId': groupId,
      'paidById': paidById,
      'userId': userId,
      'shares': shares.map((share) => share.toJson()).toList(),
    };
  }
}
