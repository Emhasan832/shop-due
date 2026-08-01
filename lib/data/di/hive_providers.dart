import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/repositories/customer_repository.dart';
import '../../core/domain/repositories/due_repository.dart';
import '../../core/domain/repositories/payment_repository.dart';
import '../../core/domain/repositories/reminder_repository.dart';
import '../../core/domain/repositories/settings_repository.dart';
import '../../core/domain/repositories/transaction_repository.dart';
import '../datasources/local/hive_boxes.dart';
import '../datasources/local/hive_local_source.dart';
import '../datasources/local/hive_service.dart';
import '../repositories/customer_repository_impl.dart';
import '../repositories/due_repository_impl.dart';
import '../repositories/payment_repository_impl.dart';
import '../repositories/reminder_repository_impl.dart';
import '../repositories/settings_repository_impl.dart';
import '../repositories/transaction_repository_impl.dart';

/// Emits a signal whenever any customer/transaction/due/payment record changes.
///
/// Providers watch this stream so that dashboards, reports and lists refresh
/// automatically after every add/edit/delete without any manual refresh.
final appDataChangesProvider = StreamProvider<Object?>((ref) {
  final service = ref.watch(hiveServiceProvider);
  final controller = StreamController<Object?>.broadcast();
  for (final boxName in const [
    HiveBoxes.customers,
    HiveBoxes.transactions,
    HiveBoxes.dues,
    HiveBoxes.payments,
  ]) {
    service.watch(boxName).listen(
      controller.add,
      onError: controller.addError,
    );
  }
  ref.onDispose(() => controller.close());
  return controller.stream;
});

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService.instance;
});

final hiveLocalSourceProvider = Provider<HiveLocalSource>((ref) {
  return HiveLocalSource.instance;
});

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepositoryImpl();
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl();
});

final dueRepositoryProvider = Provider<DueRepository>((ref) {
  return DueRepositoryImpl();
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl();
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepositoryImpl();
});
