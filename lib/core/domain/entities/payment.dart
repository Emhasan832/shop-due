final class Payment {
  final String id;
  final String dueId;
  final String customerId;
  final double amount;
  final DateTime createdAt;

  const Payment({
    required this.id,
    required this.dueId,
    required this.customerId,
    required this.amount,
    required this.createdAt,
  });
}
