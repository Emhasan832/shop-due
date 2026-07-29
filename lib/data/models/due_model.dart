import 'package:hive_ce/hive.dart';

import '../../core/domain/entities/due.dart';

@HiveType(typeId: 5)
final class DueModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String customerId;
  @HiveField(2)
  final double amount;
  @HiveField(3)
  final double remainingAmount;
  @HiveField(4)
  final String description;
  @HiveField(5)
  final DueStatus status;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final DateTime updatedAt;

  const DueModel({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.remainingAmount,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  Due toEntity() => Due(
        id: id,
        customerId: customerId,
        amount: amount,
        remainingAmount: remainingAmount,
        description: description,
        status: status,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory DueModel.fromEntity(Due entity) => DueModel(
        id: entity.id,
        customerId: entity.customerId,
        amount: entity.amount,
        remainingAmount: entity.remainingAmount,
        description: entity.description,
        status: entity.status,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );
}
