import '../../core/domain/entities/reminder.dart';
import '../../core/domain/repositories/reminder_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../datasources/local/hive_boxes.dart';
import '../datasources/local/hive_local_source.dart';
import '../models/reminder_model.dart';

final class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl({HiveLocalSource? localSource})
      : _localSource = localSource ?? HiveLocalSource.instance;

  final HiveLocalSource _localSource;

  @override
  Future<Result<List<Reminder>>> getReminders() async {
    final result =
        await _localSource.getAll<ReminderModel>(HiveBoxes.reminders);
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<List<Reminder>>> getRemindersByCustomer(
    String customerId,
  ) async {
    final result = await _localSource.query<ReminderModel>(
      HiveBoxes.reminders,
      (model) => model.customerId == customerId,
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<Reminder?>> getReminder(String id) async {
    final result =
        await _localSource.get<ReminderModel>(HiveBoxes.reminders, id);
    return result.fold(
      (model) => Success(model?.toEntity()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<void>> saveReminder(Reminder reminder) async {
    try {
      final model = ReminderModel.fromEntity(reminder);
      return await _localSource.put(HiveBoxes.reminders, reminder.id, model);
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteReminder(String id) async {
    return await _localSource.delete(HiveBoxes.reminders, id);
  }
}
