import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';

const _uuid = Uuid();

String? _nullIfEmpty(String? value) {
  final trimmed = value?.trim();
  return trimmed?.isEmpty == true ? null : trimmed;
}

final customersListProvider =
    FutureProvider<List<Customer>>((ref) async {
  final repo = ref.watch(customerRepositoryProvider);
  final result = await repo.getCustomers();
  return result.dataOrNull ?? [];
});

final customerByIdProvider =
    FutureProvider.family<Customer?, String>((ref, id) async {
  final repo = ref.watch(customerRepositoryProvider);
  final result = await repo.getCustomer(id);
  return result.dataOrNull;
});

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
