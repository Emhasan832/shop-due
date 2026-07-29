import '../../errors/result.dart';
import '../entities/transaction.dart';

abstract interface class TransactionRepository {
  Future<Result<List<Transaction>>> getTransactions();

  Future<Result<Transaction?>> getTransaction(String id);

  Future<Result<List<Transaction>>> getTransactionsByCustomer(
    String customerId,
  );

  Future<Result<void>> saveTransaction(Transaction transaction);

  Future<Result<void>> deleteTransaction(String id);
}
