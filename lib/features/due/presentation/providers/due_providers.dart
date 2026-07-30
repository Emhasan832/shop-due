import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/entities/due.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';

const _uuid = Uuid();

final customerDuesProvider =
    FutureProvider.family<List<Due>, String>((ref, customerId) async {
  final repo = ref.watch(dueRepositoryProvider);
  final result = await repo.getDuesByCustomer(customerId);
  return result.dataOrNull ?? [];
});

final duePaymentsProvider =
    FutureProvider.family<List<Payment>, String>((ref, dueId) async {
  final repo = ref.watch(paymentRepositoryProvider);
  final result = await repo.getPaymentsByDue(dueId);
  return result.dataOrNull ?? [];
});

final class CustomerBalance {
  final double totalDue;
  final double totalPaid;
  final double remaining;

  const CustomerBalance({
    required this.totalDue,
    required this.totalPaid,
    required this.remaining,
  });
}

final customerBalanceProvider =
    FutureProvider.family<CustomerBalance, String>((ref, customerId) async {
  final dueRepo = ref.watch(dueRepositoryProvider);
  final paymentRepo = ref.watch(paymentRepositoryProvider);

  final duesResult = await dueRepo.getDuesByCustomer(customerId);
  final paymentsResult = await paymentRepo.getPaymentsByCustomer(customerId);

  final dues = duesResult.dataOrNull ?? [];
  final payments = paymentsResult.dataOrNull ?? [];

  final totalDue =
      dues.fold<double>(0, (sum, d) => sum + d.amount);
  final totalPaid =
      payments.fold<double>(0, (sum, p) => sum + p.amount);

  return CustomerBalance(
    totalDue: totalDue,
    totalPaid: totalPaid,
    remaining: totalDue - totalPaid,
  );
});

sealed class DueFormState {
  const DueFormState();
}

final class DueFormInitial extends DueFormState {
  const DueFormInitial();
}

final class DueFormSaving extends DueFormState {
  const DueFormSaving();
}

final class DueFormSuccess extends DueFormState {
  const DueFormSuccess();
}

final class DueFormError extends DueFormState {
  final String message;
  const DueFormError(this.message);
}

final dueFormNotifierProvider =
    NotifierProvider<DueFormNotifier, DueFormState>(DueFormNotifier.new);

final class DueFormNotifier extends Notifier<DueFormState> {
  @override
  DueFormState build() => const DueFormInitial();

  Future<void> save({
    required String customerId,
    required double amount,
    required String description,
  }) async {
    state = const DueFormSaving();

    final now = DateTime.now();
    final due = Due(
      id: _uuid.v4(),
      customerId: customerId,
      amount: amount,
      remainingAmount: amount,
      description: description.trim(),
      status: DueStatus.active,
      createdAt: now,
      updatedAt: now,
    );

    final result = await ref.read(dueRepositoryProvider).saveDue(due);
    result.fold(
      (_) => state = const DueFormSuccess(),
      (failure) => state = DueFormError(failure.message),
    );
  }

  void reset() => state = const DueFormInitial();
}

sealed class PaymentFormState {
  const PaymentFormState();
}

final class PaymentFormInitial extends PaymentFormState {
  const PaymentFormInitial();
}

final class PaymentFormSaving extends PaymentFormState {
  const PaymentFormSaving();
}

final class PaymentFormSuccess extends PaymentFormState {
  const PaymentFormSuccess();
}

final class PaymentFormError extends PaymentFormState {
  final String message;
  const PaymentFormError(this.message);
}

final paymentFormNotifierProvider =
    NotifierProvider<PaymentFormNotifier, PaymentFormState>(
  PaymentFormNotifier.new,
);

final class PaymentFormNotifier extends Notifier<PaymentFormState> {
  @override
  PaymentFormState build() => const PaymentFormInitial();

  Future<void> pay({
    required String customerId,
    required String dueId,
    required double amount,
    required double currentRemaining,
  }) async {
    state = const PaymentFormSaving();

    final now = DateTime.now();
    final newRemaining = currentRemaining - amount;
    final newStatus =
        newRemaining == 0 ? DueStatus.paid : DueStatus.partiallyPaid;

    final dueRepo = ref.read(dueRepositoryProvider);
    final existingResult = await dueRepo.getDue(dueId);
    final existing = existingResult.dataOrNull;
    if (existing == null) {
      state = PaymentFormError(
        existingResult.failureOrNull?.message ?? 'Due not found',
      );
      return;
    }

    final updatedDue = Due(
      id: existing.id,
      customerId: existing.customerId,
      amount: existing.amount,
      remainingAmount: newRemaining,
      description: existing.description,
      status: newStatus,
      createdAt: existing.createdAt,
      updatedAt: now,
    );

    final payment = Payment(
      id: _uuid.v4(),
      dueId: dueId,
      customerId: customerId,
      amount: amount,
      createdAt: now,
    );

    final saveDueResult = await dueRepo.saveDue(updatedDue);
    if (saveDueResult is Error) {
      state = PaymentFormError(saveDueResult.failure.message);
      return;
    }

    final paymentRepo = ref.read(paymentRepositoryProvider);
    final savePaymentResult = await paymentRepo.savePayment(payment);
    savePaymentResult.fold(
      (_) => state = const PaymentFormSuccess(),
      (failure) => state = PaymentFormError(failure.message),
    );
  }

  void reset() => state = const PaymentFormInitial();
}
