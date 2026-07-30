import 'package:hive_ce/hive.dart';

import '../../../core/errors/result.dart';
import 'hive_service.dart';

final class HiveLocalSource {
  HiveLocalSource._();

  static final HiveLocalSource _instance = HiveLocalSource._();
  static HiveLocalSource get instance => _instance;

  HiveService get _service => HiveService.instance;

  Future<Result<void>> init() => _service.init();

  bool get isInitialized => true;

  Future<Result<T?>> get<T>(String boxName, String key) => _service.get<T>(boxName, key);

  Future<Result<List<T>>> getAll<T>(String boxName) => _service.getAll<T>(boxName);

  Future<Result<void>> put<T>(String boxName, String key, T value) => _service.put<T>(boxName, key, value);

  Future<Result<void>> delete<T>(String boxName, String key) => _service.delete<T>(boxName, key);

  Future<Result<void>> clear<T>(String boxName) => _service.clear(boxName);

  Future<Result<List<T>>> query<T>(String boxName, bool Function(T) test) => _service.query<T>(boxName, test);

  Future<Result<int>> count<T>(String boxName) => _service.count(boxName);

  Future<Result<bool>> containsKey<T>(String boxName, String key) => _service.containsKey(boxName, key);

  Stream<BoxEvent> watch<T>(String boxName) => _service.watch(boxName);
}
