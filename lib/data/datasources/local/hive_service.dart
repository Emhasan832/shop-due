import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/logger/app_logger.dart';
import '../../models/adapters/customer_model_adapter.dart';
import '../../models/adapters/due_model_adapter.dart';
import '../../models/adapters/payment_model_adapter.dart';
import '../../models/adapters/reminder_model_adapter.dart';
import '../../models/adapters/settings_model_adapter.dart';
import '../../models/adapters/transaction_model_adapter.dart';
import 'hive_boxes.dart';

final class HiveService {
  HiveService._();

  static final HiveService _instance = HiveService._();
  static HiveService get instance => _instance;

  bool _initialized = false;
  bool _initializing = false;

  Future<Result<void>> init() async {
    if (_initialized) return const Success(null);
    if (_initializing) {
      await Future.doWhile(() => _initializing);
      return const Success(null);
    }

    _initializing = true;

    try {
      await Hive.initFlutter();
    } catch (e) {
      _initializing = false;
      AppLogger.error('Hive initFlutter failed', e);
      return const Error(UnknownFailure(message: 'Failed to initialize Hive'));
    }

    _registerAdapters();

    for (final boxName in HiveBoxes.all) {
      try {
        if (!Hive.isBoxOpen(boxName)) {
          await Hive.openBox<dynamic>(boxName);
        }
      } catch (e) {
        AppLogger.error('Failed to open Hive box: $boxName', e);
      }
    }

    _initialized = true;
    _initializing = false;
    AppLogger.info('Hive initialized successfully');
    return const Success(null);
  }

  void _registerAdapters() {
    try { Hive.registerAdapter(CustomerModelAdapter()); } catch (_) {}
    try { Hive.registerAdapter(TransactionModelAdapter()); } catch (_) {}
    try { Hive.registerAdapter(SettingsModelAdapter()); } catch (_) {}
    try { Hive.registerAdapter(DueModelAdapter()); } catch (_) {}
    try { Hive.registerAdapter(PaymentModelAdapter()); } catch (_) {}
    try { Hive.registerAdapter(ReminderModelAdapter()); } catch (_) {}
    try { Hive.registerAdapter(TransactionStatusAdapter()); } catch (_) {}
    try { Hive.registerAdapter(TransactionTypeAdapter()); } catch (_) {}
  }

  Box<dynamic> _box(String name) {
    if (!_initialized) {
      throw StateError('Hive not initialized. Call init() first.');
    }
    return Hive.box<dynamic>(name);
  }

  Future<Result<T?>> get<T>(String boxName, String key) async {
    try {
      return Success(_box(boxName).get(key) as T?);
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Future<Result<List<T>>> getAll<T>(String boxName) async {
    try {
      return Success(_box(boxName).values.cast<T>().toList());
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Future<Result<void>> put<T>(String boxName, String key, T value) async {
    try {
      await _box(boxName).put(key, value);
      return const Success(null);
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Future<Result<void>> delete<T>(String boxName, String key) async {
    try {
      await _box(boxName).delete(key);
      return const Success(null);
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Future<Result<void>> clear(String boxName) async {
    try {
      await _box(boxName).clear();
      return const Success(null);
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Future<Result<List<T>>> query<T>(
    String boxName,
    bool Function(T) test,
  ) async {
    try {
      return Success(_box(boxName).values.cast<T>().where(test).toList());
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Future<Result<int>> count(String boxName) async {
    try {
      return Success(_box(boxName).length);
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Future<Result<bool>> containsKey(String boxName, String key) async {
    try {
      return Success(_box(boxName).containsKey(key));
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  Stream<BoxEvent> watch(String boxName) {
    try {
      return _box(boxName).watch();
    } catch (e) {
      AppLogger.error('Hive watch failed for box: $boxName', e);
      return const Stream.empty();
    }
  }
}
