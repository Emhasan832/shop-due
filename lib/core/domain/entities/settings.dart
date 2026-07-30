enum ThemeModePreference { light, dark, system }

final class Settings {
  final String shopName;
  final String ownerName;
  final String phone;
  final String email;
  final String businessAddress;
  final ThemeModePreference themeMode;
  final String currency;
  final String language;
  final DateTime? lastSync;

  static const defaultSettings = Settings(
    shopName: 'Shop Due',
    ownerName: 'Owner',
    phone: '',
    email: '',
    businessAddress: '',
    themeMode: ThemeModePreference.system,
    currency: 'USD',
    language: 'en',
  );

  const Settings({
    required this.shopName,
    required this.ownerName,
    this.phone = '',
    this.email = '',
    this.businessAddress = '',
    required this.themeMode,
    required this.currency,
    this.language = 'en',
    this.lastSync,
  });

  Settings copyWith({
    String? shopName,
    String? ownerName,
    String? phone,
    String? email,
    String? businessAddress,
    ThemeModePreference? themeMode,
    String? currency,
    String? language,
    DateTime? lastSync,
  }) =>
      Settings(
        shopName: shopName ?? this.shopName,
        ownerName: ownerName ?? this.ownerName,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        businessAddress: businessAddress ?? this.businessAddress,
        themeMode: themeMode ?? this.themeMode,
        currency: currency ?? this.currency,
        language: language ?? this.language,
        lastSync: lastSync ?? this.lastSync,
      );
}
