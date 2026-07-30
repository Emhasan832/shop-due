import 'package:hive_ce/hive.dart';

import '../../core/domain/entities/settings.dart';

@HiveType(typeId: 3)
final class SettingsModel {
  @HiveField(0)
  final ThemeModePreference themeMode;
  @HiveField(1)
  final String currency;
  @HiveField(2)
  final String language;
  @HiveField(4)
  final DateTime? lastSync;
  @HiveField(5)
  final String shopName;
  @HiveField(6)
  final String ownerName;
  @HiveField(7)
  final String phone;
  @HiveField(8)
  final String email;
  @HiveField(9)
  final String businessAddress;

  const SettingsModel({
    required this.themeMode,
    required this.currency,
    required this.language,
    this.lastSync,
    required this.shopName,
    required this.ownerName,
    this.phone = '',
    this.email = '',
    this.businessAddress = '',
  });

  Settings toEntity() => Settings(
        themeMode: themeMode,
        currency: currency,
        language: language,
        lastSync: lastSync,
        shopName: shopName,
        ownerName: ownerName,
        phone: phone,
        email: email,
        businessAddress: businessAddress,
      );

  factory SettingsModel.fromEntity(Settings entity) => SettingsModel(
        themeMode: entity.themeMode,
        currency: entity.currency,
        language: entity.language,
        lastSync: entity.lastSync,
        shopName: entity.shopName,
        ownerName: entity.ownerName,
        phone: entity.phone,
        email: entity.email,
        businessAddress: entity.businessAddress,
      );
}
