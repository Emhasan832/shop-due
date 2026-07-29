import 'package:hive_ce/hive.dart';

import '../../core/domain/entities/customer.dart';

@HiveType(typeId: 0)
final class CustomerModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String email;
  @HiveField(3)
  final String? phone;
  @HiveField(4)
  final String? address;
  @HiveField(5)
  final String? avatarUrl;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final DateTime updatedAt;

  const CustomerModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  Customer toEntity() => Customer(
        id: id,
        name: name,
        email: email,
        phone: phone,
        address: address,
        avatarUrl: avatarUrl,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory CustomerModel.fromEntity(Customer entity) => CustomerModel(
        id: entity.id,
        name: entity.name,
        email: entity.email,
        phone: entity.phone,
        address: entity.address,
        avatarUrl: entity.avatarUrl,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );
}
