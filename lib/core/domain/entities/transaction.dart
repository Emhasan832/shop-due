enum TransactionStatus { pending, completed, cancelled, refunded }

enum TransactionType { sale, due, payment, generate }

final class TransactionItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  const TransactionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalPrice => quantity * unitPrice;
}

final class Transaction {
  final String id;
  final String customerId;
  final double amount;
  final TransactionStatus status;
  final TransactionType type;
  final String description;
  final List<TransactionItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Transaction({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.status,
    required this.type,
    required this.description,
    this.items = const [],
    required this.createdAt,
    required this.updatedAt,
  });
}
