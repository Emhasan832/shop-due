import '../../errors/result.dart';
import '../entities/reminder.dart';

abstract interface class ReminderRepository {
  Future<Result<List<Reminder>>> getReminders();

  Future<Result<List<Reminder>>> getRemindersByCustomer(String customerId);

  Future<Result<Reminder?>> getReminder(String id);

  Future<Result<void>> saveReminder(Reminder reminder);

  Future<Result<void>> deleteReminder(String id);
}
