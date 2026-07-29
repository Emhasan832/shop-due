import 'package:hive_ce/hive.dart';

import '../../core/domain/entities/payment.dart';

@HiveType(typeId: 6)
final class PaymentModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String dueId;
  @HiveField(2)
  final String customerId;
  @HiveField(3)
  final double amount;
  @HiveField(4)
  final DateTime createdAt;

  const PaymentModel({
    required this.id,
    required this.dueId,
    required this.customerId,
    required this.amount,
    required this.createdAt,
  });

  Payment toEntity() => Payment(
        id: id,
        dueId: dueId,
        customerId: customerId,
        amount: amount,
        createdAt: createdAt,
      );

  factory PaymentModel.fromEntity(Payment entity) => PaymentModel(
        id: entity.id,
        dueId: entity.dueId,
        customerId: entity.customerId,
        amount: entity.amount,
        createdAt: entity.createdAt,
      );
}
