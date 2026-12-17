class MemberBalance {
  final int userId;
  final int paidCents;
  final int owedCents;
  final int balanceCents;

  MemberBalance({
    required this.userId,
    required this.paidCents,
    required this.owedCents,
    required this.balanceCents,
  });

  factory MemberBalance.fromJson(Map<String, dynamic> json) {
    return MemberBalance(
      userId: json['userId'] as int,
      paidCents: json['paidCents'] as int,
      owedCents: json['owedCents'] as int,
      balanceCents: json['balanceCents'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'paidCents': paidCents,
      'owedCents': owedCents,
      'balanceCents': balanceCents,
    };
  }
}

class SuggestedTransfer {
  final int fromUserId;
  final int toUserId;
  final int amountCents;

  SuggestedTransfer({
    required this.fromUserId,
    required this.toUserId,
    required this.amountCents,
  });

  factory SuggestedTransfer.fromJson(Map<String, dynamic> json) {
    return SuggestedTransfer(
      fromUserId: json['fromUserId'] as int,
      toUserId: json['toUserId'] as int,
      amountCents: json['amountCents'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amountCents': amountCents,
    };
  }
}

class ExpenseBalance {
  final String currency;
  final List<MemberBalance> members;
  final List<SuggestedTransfer> transfers;

  ExpenseBalance({
    required this.currency,
    required this.members,
    required this.transfers,
  });

  int balanceOf(int? userId) {
    return members
        .where((member) => member.userId == userId)
        .fold(0, (sum, member) => sum + member.balanceCents);
  }

  factory ExpenseBalance.fromJson(Map<String, dynamic> json) {
    return ExpenseBalance(
      currency: json['currency'] as String? ?? 'EUR',
      members: (json['members'] as List<dynamic>)
          .map((member) =>
              MemberBalance.fromJson(member as Map<String, dynamic>))
          .toList(),
      transfers: (json['transfers'] as List<dynamic>)
          .map((transfer) =>
              SuggestedTransfer.fromJson(transfer as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currency': currency,
      'members': members.map((member) => member.toJson()).toList(),
      'transfers': transfers.map((transfer) => transfer.toJson()).toList(),
    };
  }
}
