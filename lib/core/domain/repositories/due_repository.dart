import '../../errors/result.dart';
import '../entities/due.dart';

abstract interface class DueRepository {
  Future<Result<List<Due>>> getDues();

  Future<Result<List<Due>>> getDuesByCustomer(String customerId);

  Future<Result<Due?>> getDue(String id);

  Future<Result<void>> saveDue(Due due);

  Future<Result<void>> deleteDue(String id);
}
