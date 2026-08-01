import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/due.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/due_repository.dart';
import '../../../../core/domain/repositories/payment_repository.dart';
import '../../../../core/domain/repositories/transaction_repository.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';

const _uuid = Uuid();

String? _nullIfEmpty(String? value) {
  final trimmed = value?.trim();
  return trimmed?.isEmpty == true ? null : trimmed;
}

final customersListProvider =
    FutureProvider<List<Customer>>((ref) async {
  ref.watch(appDataChangesProvider);
  final repo = ref.watch(customerRepositoryProvider);
  final result = await repo.getCustomers();
  return result.dataOrNull ?? [];
});

final customerBalancesProvider =
    FutureProvider<Map<String, double>>((ref) async {
  ref.watch(appDataChangesProvider);
  final dueRepo = ref.watch(dueRepositoryProvider);
  final paymentRepo = ref.watch(paymentRepositoryProvider);

  final duesResult = await dueRepo.getDues();
  final paymentsResult = await paymentRepo.getPayments();

  final balances = <String, double>{};
  for (final due in duesResult.dataOrNull ?? const <Due>[]) {
    balances[due.customerId] = (balances[due.customerId] ?? 0) + due.amount;
  }
  for (final payment in paymentsResult.dataOrNull ?? const <Payment>[]) {
    balances[payment.customerId] =
        (balances[payment.customerId] ?? 0) - payment.amount;
  }
  return balances;
});

final customerByIdProvider =
    FutureProvider.family<Customer?, String>((ref, id) async {
  ref.watch(appDataChangesProvider);
  final repo = ref.watch(customerRepositoryProvider);
  final result = await repo.getCustomer(id);
  return result.dataOrNull;
});

/// Deletes a customer along with all of their dues, payments and transactions
/// so dashboards and reports never count data from deleted customers.
Future<Result<void>> deleteCustomerWithData({
  required CustomerRepository customerRepository,
  required TransactionRepository transactionRepository,
  required DueRepository dueRepository,
  required PaymentRepository paymentRepository,
  required String customerId,
}) async {
  final transactions =
      (await transactionRepository.getTransactions()).dataOrNull ?? [];
  for (final t in transactions.where((t) => t.customerId == customerId)) {
    await transactionRepository.deleteTransaction(t.id);
  }

  final dues = (await dueRepository.getDues()).dataOrNull ?? [];
  for (final d in dues.where((d) => d.customerId == customerId)) {
    await dueRepository.deleteDue(d.id);
  }

  final payments = (await paymentRepository.getPayments()).dataOrNull ?? [];
  for (final p in payments.where((p) => p.customerId == customerId)) {
    await paymentRepository.deletePayment(p.id);
  }

  return customerRepository.deleteCustomer(customerId);
}

sealed class CustomerFormState {
  const CustomerFormState();
}

final class CustomerFormInitial extends CustomerFormState {
  const CustomerFormInitial();
}

final class CustomerFormSaving extends CustomerFormState {
  const CustomerFormSaving();
}

final class CustomerFormSuccess extends CustomerFormState {
  const CustomerFormSuccess();
}

final class CustomerFormError extends CustomerFormState {
  final String message;
  const CustomerFormError(this.message);
}

final customerFormNotifierProvider =
    NotifierProvider<CustomerFormNotifier, CustomerFormState>(
  CustomerFormNotifier.new,
);

final class CustomerFormNotifier extends Notifier<CustomerFormState> {
  @override
  CustomerFormState build() => const CustomerFormInitial();

  Future<void> save({
    required String? customerId,
    required String name,
    required String email,
    String? phone,
    String? address,
    String? avatarUrl,
  }) async {
    state = const CustomerFormSaving();

    DateTime createdAt;
    if (customerId != null) {
      final existingResult =
          await ref.read(customerRepositoryProvider).getCustomer(customerId);
      final existing = existingResult.dataOrNull;
      if (existing == null) {
        state = const CustomerFormError('Customer not found');
        return;
      }
      createdAt = existing.createdAt;
    } else {
      createdAt = DateTime.now();
    }

    final customer = Customer(
      id: customerId ?? _uuid.v4(),
      name: name.trim(),
      email: email.trim(),
      phone: _nullIfEmpty(phone),
      address: _nullIfEmpty(address),
      avatarUrl: _nullIfEmpty(avatarUrl),
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );

    final result =
        await ref.read(customerRepositoryProvider).saveCustomer(customer);
    result.fold(
      (_) => state = const CustomerFormSuccess(),
      (failure) => state = CustomerFormError(failure.message),
    );
  }

  void reset() => state = const CustomerFormInitial();
}
