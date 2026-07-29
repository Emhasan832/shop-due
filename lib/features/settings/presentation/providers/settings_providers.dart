import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/settings.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/services/sync_service.dart';
import '../../../../data/di/hive_providers.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

final syncServiceProvider = Provider<SyncService>((ref) {
  final connectivity = ref.watch(connectivityServiceProvider);
  final service = SyncService(connectivity: connectivity);
  ref.onDispose(() => service.dispose());
  return service;
});

final isOnlineProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onStatusChanged;
});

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

  Future<void> save() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.saveSettings(state);
    final sync = ref.read(syncServiceProvider);
    await sync.enqueueSettings(state);
    ref.invalidate(settingsProvider);
  }

  void updateShopName(String value) => state = state.copyWith(shopName: value);
  void updateOwnerName(String value) => state = state.copyWith(ownerName: value);
  void updateCurrency(String value) => state = state.copyWith(currency: value);
  void updateThemeMode(ThemeModePreference value) => state = state.copyWith(themeMode: value);
}

final settingsFormProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
