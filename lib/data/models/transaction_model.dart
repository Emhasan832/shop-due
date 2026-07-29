import 'package:hive_ce/hive.dart';

import '../../core/domain/entities/transaction.dart';

@HiveType(typeId: 1)
final class TransactionItemModel {
  @HiveField(0)
  final String productId;
  @HiveField(1)
  final String productName;
  @HiveField(2)
  final int quantity;
  @HiveField(3)
  final double unitPrice;

  const TransactionItemModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  TransactionItem toEntity() => TransactionItem(
        productId: productId,
        productName: productName,
        quantity: quantity,
        unitPrice: unitPrice,
      );

  factory TransactionItemModel.fromEntity(TransactionItem entity) =>
      TransactionItemModel(
        productId: entity.productId,
        productName: entity.productName,
        quantity: entity.quantity,
        unitPrice: entity.unitPrice,
      );
}

@HiveType(typeId: 2)
final class TransactionModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String customerId;
  @HiveField(2)
  final double amount;
  @HiveField(3)
  final TransactionStatus status;
  @HiveField(4)
  final List<TransactionItemModel> items;
  @HiveField(5)
  final DateTime createdAt;
  @HiveField(6)
  final DateTime updatedAt;
  @HiveField(7)
  final TransactionType type;
  @HiveField(8)
  final String description;

  const TransactionModel({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.status,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
    required this.type,
    required this.description,
  });

  Transaction toEntity() => Transaction(
        id: id,
        customerId: customerId,
        amount: amount,
        status: status,
        type: type,
        description: description,
        items: items.map((e) => e.toEntity()).toList(),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory TransactionModel.fromEntity(Transaction entity) => TransactionModel(
        id: entity.id,
        customerId: entity.customerId,
        amount: entity.amount,
        status: entity.status,
        type: entity.type,
        description: entity.description,
        items: entity.items
            .map((e) => TransactionItemModel.fromEntity(e))
            .toList(),
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );
}
