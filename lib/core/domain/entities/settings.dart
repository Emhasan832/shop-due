enum ThemeModePreference { light, dark, system }

final class Settings {
  final String shopName;
  final String ownerName;
  final ThemeModePreference themeMode;
  final String currency;
  final String language;
  final bool notificationsEnabled;
  final DateTime? lastSync;

  static const defaultSettings = Settings(
    shopName: 'Shop Due',
    ownerName: 'Owner',
    themeMode: ThemeModePreference.system,
    currency: 'USD',
    language: 'en',
    notificationsEnabled: true,
  );

  const Settings({
    required this.shopName,
    required this.ownerName,
    required this.themeMode,
    required this.currency,
    this.language = 'en',
    this.notificationsEnabled = true,
    this.lastSync,
  });

  Settings copyWith({
    String? shopName,
    String? ownerName,
    ThemeModePreference? themeMode,
    String? currency,
    String? language,
    bool? notificationsEnabled,
    DateTime? lastSync,
  }) =>
      Settings(
        shopName: shopName ?? this.shopName,
        ownerName: ownerName ?? this.ownerName,
        themeMode: themeMode ?? this.themeMode,
        currency: currency ?? this.currency,
        language: language ?? this.language,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        lastSync: lastSync ?? this.lastSync,
      );
}
