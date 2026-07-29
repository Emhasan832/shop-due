import '../../errors/result.dart';
import '../entities/settings.dart';

abstract interface class SettingsRepository {
  Future<Result<Settings>> getSettings();

  Future<Result<void>> saveSettings(Settings settings);
}
