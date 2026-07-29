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
  @HiveField(3)
  final bool notificationsEnabled;
  @HiveField(4)
  final DateTime? lastSync;
  @HiveField(5)
  final String shopName;
  @HiveField(6)
  final String ownerName;

  const SettingsModel({
    required this.themeMode,
    required this.currency,
    required this.language,
    required this.notificationsEnabled,
    this.lastSync,
    required this.shopName,
    required this.ownerName,
  });

  Settings toEntity() => Settings(
        themeMode: themeMode,
        currency: currency,
        language: language,
        notificationsEnabled: notificationsEnabled,
        lastSync: lastSync,
        shopName: shopName,
        ownerName: ownerName,
      );

  factory SettingsModel.fromEntity(Settings entity) => SettingsModel(
        themeMode: entity.themeMode,
        currency: entity.currency,
        language: entity.language,
        notificationsEnabled: entity.notificationsEnabled,
        lastSync: entity.lastSync,
        shopName: entity.shopName,
        ownerName: entity.ownerName,
      );
}
