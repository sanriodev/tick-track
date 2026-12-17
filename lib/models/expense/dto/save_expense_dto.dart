import 'package:ticktrack/util/date_only.dart';

class SaveExpenseDto {
  final int? id;
  final int groupId;
  final String title;
  final int amountCents;
  final DateTime spentOn;
  final int paidById;
  final List<int> participantIds;

  SaveExpenseDto({
    required this.groupId,
    required this.title,
    required this.amountCents,
    required this.spentOn,
    required this.paidById,
    required this.participantIds,
    this.id,
  });

  bool get isUpdate => id != null;

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (id == null) 'groupId': groupId,
      'title': title,
      'amountCents': amountCents,
      'spentOn': toIsoDate(spentOn),
      'paidById': paidById,
      'participantIds': participantIds,
    };
  }
}
