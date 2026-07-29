import '../../core/domain/entities/transaction.dart';
import '../../core/domain/repositories/transaction_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../datasources/local/hive_boxes.dart';
import '../datasources/local/hive_local_source.dart';
import '../models/transaction_model.dart';

final class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({HiveLocalSource? localSource})
      : _localSource = localSource ?? HiveLocalSource.instance;

  final HiveLocalSource _localSource;

  @override
  Future<Result<List<Transaction>>> getTransactions() async {
    final result = await _localSource.getAll<TransactionModel>(
      HiveBoxes.transactions,
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<Transaction?>> getTransaction(String id) async {
    final result = await _localSource.get<TransactionModel>(
      HiveBoxes.transactions,
      id,
    );
    return result.fold(
      (model) => Success(model?.toEntity()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<List<Transaction>>> getTransactionsByCustomer(
    String customerId,
  ) async {
    final result = await _localSource.query<TransactionModel>(
      HiveBoxes.transactions,
      (model) => model.customerId == customerId,
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<void>> saveTransaction(Transaction transaction) async {
    try {
      final model = TransactionModel.fromEntity(transaction);
      return await _localSource.put(
        HiveBoxes.transactions,
        transaction.id,
        model,
      );
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteTransaction(String id) async {
    return await _localSource.delete(HiveBoxes.transactions, id);
  }
}
