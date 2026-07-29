abstract final class AppConstants {
  static const String appName = 'Shop Due';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Shop Due - Your trusted marketplace';

  static const int pageSize = 20;
  static const int searchDebounceMilliseconds = 500;
  static const int maxRetries = 3;

  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration cacheExpiry = Duration(hours: 1);
  static const Duration sessionTimeout = Duration(days: 7);

  static const String defaultLocale = 'en';
  static const String defaultCurrency = 'USD';
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
}
