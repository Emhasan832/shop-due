import '../../core/domain/entities/due.dart';
import '../../core/domain/repositories/due_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../datasources/local/hive_boxes.dart';
import '../datasources/local/hive_local_source.dart';
import '../models/due_model.dart';

final class DueRepositoryImpl implements DueRepository {
  DueRepositoryImpl({HiveLocalSource? localSource})
      : _localSource = localSource ?? HiveLocalSource.instance;

  final HiveLocalSource _localSource;

  @override
  Future<Result<List<Due>>> getDues() async {
    final result = await _localSource.getAll<DueModel>(HiveBoxes.dues);
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<List<Due>>> getDuesByCustomer(String customerId) async {
    final result = await _localSource.query<DueModel>(
      HiveBoxes.dues,
      (model) => model.customerId == customerId,
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<Due?>> getDue(String id) async {
    final result = await _localSource.get<DueModel>(HiveBoxes.dues, id);
    return result.fold(
      (model) => Success(model?.toEntity()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<void>> saveDue(Due due) async {
    try {
      final model = DueModel.fromEntity(due);
      return await _localSource.put(HiveBoxes.dues, due.id, model);
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteDue(String id) async {
    return await _localSource.delete(HiveBoxes.dues, id);
  }
}
