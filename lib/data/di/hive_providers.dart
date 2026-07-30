import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/repositories/customer_repository.dart';
import '../../core/domain/repositories/due_repository.dart';
import '../../core/domain/repositories/payment_repository.dart';
import '../../core/domain/repositories/settings_repository.dart';
import '../../core/domain/repositories/transaction_repository.dart';
import '../datasources/local/hive_local_source.dart';
import '../datasources/local/hive_service.dart';
import '../repositories/customer_repository_impl.dart';
import '../repositories/due_repository_impl.dart';
import '../repositories/payment_repository_impl.dart';
import '../repositories/settings_repository_impl.dart';
import '../repositories/transaction_repository_impl.dart';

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
