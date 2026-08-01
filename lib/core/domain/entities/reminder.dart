final class Reminder {
  final String id;
  final String customerId;
  final double amount;
  final String note;
  final DateTime remindDate;
  final bool isDone;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Reminder({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.note,
    required this.remindDate,
    required this.isDone,
    required this.createdAt,
    required this.updatedAt,
  });

  Reminder copyWith({
    String? id,
    String? customerId,
    double? amount,
    String? note,
    DateTime? remindDate,
    bool? isDone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Reminder(
        id: id ?? this.id,
        customerId: customerId ?? this.customerId,
        amount: amount ?? this.amount,
        note: note ?? this.note,
        remindDate: remindDate ?? this.remindDate,
        isDone: isDone ?? this.isDone,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
