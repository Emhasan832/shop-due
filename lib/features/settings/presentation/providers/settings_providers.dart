import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/settings.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';

final settingsProvider = FutureProvider<Settings>((ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  final result = await repo.getSettings();
  return result.dataOrNull ?? Settings.defaultSettings;
});

final class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() => Settings.defaultSettings;

  Future<void> load() async {
    final repo = ref.read(settingsRepositoryProvider);
    final result = await repo.getSettings();
    if (result case Success(:final data)) {
      state = data;
    }
  }

  Future<String?> save() async {
    final repo = ref.read(settingsRepositoryProvider);
    final result = await repo.saveSettings(state);
    if (result is Error) return result.failure.message;
    ref.invalidate(settingsProvider);
    return null;
  }

  void updateShopName(String value) => state = state.copyWith(shopName: value);
  void updateOwnerName(String value) => state = state.copyWith(ownerName: value);
  void updatePhone(String value) => state = state.copyWith(phone: value);
  void updateEmail(String value) => state = state.copyWith(email: value);
  void updateBusinessAddress(String value) => state = state.copyWith(businessAddress: value);
  void updateCurrency(String value) => state = state.copyWith(currency: value);
  void updateThemeMode(ThemeModePreference value) => state = state.copyWith(themeMode: value);
  void updateLanguage(String value) => state = state.copyWith(language: value);
}

final settingsFormProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
