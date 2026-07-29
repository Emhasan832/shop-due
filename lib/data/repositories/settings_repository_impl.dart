import '../../core/domain/entities/settings.dart';
import '../../core/domain/repositories/settings_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../datasources/local/hive_boxes.dart';
import '../datasources/local/hive_local_source.dart';
import '../models/settings_model.dart';

final class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({HiveLocalSource? localSource})
      : _localSource = localSource ?? HiveLocalSource.instance;

  final HiveLocalSource _localSource;
  static const String _settingsKey = 'app_settings';

  @override
  Future<Result<Settings>> getSettings() async {
    final result = await _localSource.get<SettingsModel>(
      HiveBoxes.settings,
      _settingsKey,
    );
    return result.fold(
      (model) {
        if (model == null) {
          return Success(_defaultSettings);
        }
        return Success(model.toEntity());
      },
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<void>> saveSettings(Settings settings) async {
    try {
      final model = SettingsModel.fromEntity(settings);
      return await _localSource.put(
        HiveBoxes.settings,
        _settingsKey,
        model,
      );
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Settings get _defaultSettings => Settings.defaultSettings;
}
