enum DueStatus { active, partiallyPaid, paid, cancelled }

final class Due {
  final String id;
  final String customerId;
  final double amount;
  final double remainingAmount;
  final String description;
  final DueStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Due({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.remainingAmount,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
}
