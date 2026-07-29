import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../../core/errors/firebase_error_handler.dart';
import '../../../core/errors/result.dart';
import '../../../core/logger/app_logger.dart';
import '../../models/adapters/customer_model_adapter.dart';
import '../../models/adapters/due_model_adapter.dart';
import '../../models/adapters/payment_model_adapter.dart';
import '../../models/adapters/settings_model_adapter.dart';
import '../../models/adapters/transaction_model_adapter.dart';
import 'hive_boxes.dart';

final class HiveLocalSource {
  HiveLocalSource._();

  static final HiveLocalSource _instance = HiveLocalSource._();
  static HiveLocalSource get instance => _instance;

  bool _initialized = false;

  Future<Result<void>> init() async {
    if (_initialized) {
      return const Success(null);
    }
    try {
      await Hive.initFlutter();

      Hive.registerAdapter(CustomerModelAdapter());
      Hive.registerAdapter(TransactionModelAdapter());
      Hive.registerAdapter(SettingsModelAdapter());
      Hive.registerAdapter(TransactionStatusAdapter());
      Hive.registerAdapter(DueModelAdapter());
      Hive.registerAdapter(PaymentModelAdapter());
      Hive.registerAdapter(TransactionTypeAdapter());

      await Future.wait([
        Hive.openBox(HiveBoxes.customers),
        Hive.openBox(HiveBoxes.transactions),
        Hive.openBox(HiveBoxes.settings),
        Hive.openBox(HiveBoxes.dues),
        Hive.openBox(HiveBoxes.payments),
        Hive.openBox(HiveBoxes.syncQueue),
      ]);

      _initialized = true;
      AppLogger.info('Hive initialized successfully');
      return const Success(null);
    } catch (e) {
      AppLogger.error('Hive initialization failed', e);
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Box<T> _box<T>(String name) {
    if (!_initialized) {
      throw StateError('Hive not initialized. Call init() first.');
    }
    return Hive.box<T>(name);
  }

  Future<Result<T?>> get<T>(String boxName, String key) async {
    try {
      final box = _box<T>(boxName);
      return Success(box.get(key));
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<List<T>>> getAll<T>(String boxName) async {
    try {
      final box = _box<T>(boxName);
      return Success(box.values.toList());
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<void>> put<T>(String boxName, String key, T value) async {
    try {
      await _box<T>(boxName).put(key, value);
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<void>> delete<T>(String boxName, String key) async {
    try {
      await _box<T>(boxName).delete(key);
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<void>> clear<T>(String boxName) async {
    try {
      await _box<T>(boxName).clear();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<List<T>>> query<T>(
    String boxName,
    bool Function(T) test,
  ) async {
    try {
      final box = _box<T>(boxName);
      final results = box.values.where(test).toList();
      return Success(results);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<int>> count<T>(String boxName) async {
    try {
      final box = _box<T>(boxName);
      return Success(box.length);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<bool>> containsKey<T>(String boxName, String key) async {
    try {
      final box = _box<T>(boxName);
      return Success(box.containsKey(key));
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Stream<BoxEvent> watch<T>(String boxName) {
    return _box<T>(boxName).watch();
  }
}
