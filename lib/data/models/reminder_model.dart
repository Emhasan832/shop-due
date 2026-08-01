import 'package:hive_ce/hive.dart';

import '../../core/domain/entities/reminder.dart';

@HiveType(typeId: 7)
final class ReminderModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String customerId;
  @HiveField(2)
  final double amount;
  @HiveField(3)
  final String note;
  @HiveField(4)
  final DateTime remindDate;
  @HiveField(5)
  final bool isDone;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final DateTime updatedAt;

  const ReminderModel({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.note,
    required this.remindDate,
    required this.isDone,
    required this.createdAt,
    required this.updatedAt,
  });

  Reminder toEntity() => Reminder(
        id: id,
        customerId: customerId,
        amount: amount,
        note: note,
        remindDate: remindDate,
        isDone: isDone,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory ReminderModel.fromEntity(Reminder entity) => ReminderModel(
        id: entity.id,
        customerId: entity.customerId,
        amount: entity.amount,
        note: entity.note,
        remindDate: entity.remindDate,
        isDone: entity.isDone,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );
}
