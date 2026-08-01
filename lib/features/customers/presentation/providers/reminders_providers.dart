import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/entities/reminder.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';

const _uuid = Uuid();

final customerRemindersProvider =
    FutureProvider.family<List<Reminder>, String>((ref, customerId) async {
  final repo = ref.watch(reminderRepositoryProvider);
  final result = await repo.getRemindersByCustomer(customerId);
  final reminders = result.dataOrNull ?? [];
  reminders.sort((a, b) => a.remindDate.compareTo(b.remindDate));
  return reminders;
});

sealed class ReminderFormState {
  const ReminderFormState();
}

final class ReminderFormInitial extends ReminderFormState {
  const ReminderFormInitial();
}

final class ReminderFormSaving extends ReminderFormState {
  const ReminderFormSaving();
}

final class ReminderFormSuccess extends ReminderFormState {
  const ReminderFormSuccess();
}

final class ReminderFormError extends ReminderFormState {
  final String message;
  const ReminderFormError(this.message);
}

final reminderFormNotifierProvider =
    NotifierProvider<ReminderFormNotifier, ReminderFormState>(
  ReminderFormNotifier.new,
);

final class ReminderFormNotifier extends Notifier<ReminderFormState> {
  @override
  ReminderFormState build() => const ReminderFormInitial();

  Future<void> save({
    required String customerId,
    required double amount,
    required String note,
    required DateTime remindDate,
  }) async {
    state = const ReminderFormSaving();

    final now = DateTime.now();
    final reminder = Reminder(
      id: _uuid.v4(),
      customerId: customerId,
      amount: amount,
      note: note.trim(),
      remindDate: remindDate,
      isDone: false,
      createdAt: now,
      updatedAt: now,
    );

    final result =
        await ref.read(reminderRepositoryProvider).saveReminder(reminder);
    result.fold(
      (_) {
        ref.invalidate(customerRemindersProvider(customerId));
        state = const ReminderFormSuccess();
      },
      (failure) => state = ReminderFormError(failure.message),
    );
  }

  Future<void> toggleDone(Reminder reminder) async {
    final updated = reminder.copyWith(
      isDone: !reminder.isDone,
      updatedAt: DateTime.now(),
    );
    final result =
        await ref.read(reminderRepositoryProvider).saveReminder(updated);
    if (result is Success) {
      ref.invalidate(customerRemindersProvider(reminder.customerId));
    }
  }

  Future<void> remove(Reminder reminder) async {
    final result =
        await ref.read(reminderRepositoryProvider).deleteReminder(reminder.id);
    if (result is Success) {
      ref.invalidate(customerRemindersProvider(reminder.customerId));
    }
  }

  void reset() => state = const ReminderFormInitial();
}
