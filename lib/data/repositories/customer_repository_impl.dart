import '../../core/domain/entities/customer.dart';
import '../../core/domain/repositories/customer_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../datasources/local/hive_boxes.dart';
import '../datasources/local/hive_local_source.dart';
import '../models/customer_model.dart';

final class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl({HiveLocalSource? localSource})
      : _localSource = localSource ?? HiveLocalSource.instance;

  final HiveLocalSource _localSource;

  @override
  Future<Result<List<Customer>>> getCustomers() async {
    final result = await _localSource.getAll<CustomerModel>(
      HiveBoxes.customers,
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<Customer?>> getCustomer(String id) async {
    final result = await _localSource.get<CustomerModel>(
      HiveBoxes.customers,
      id,
    );
    return result.fold(
      (model) => Success(model?.toEntity()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<void>> saveCustomer(Customer customer) async {
    try {
      final model = CustomerModel.fromEntity(customer);
      return await _localSource.put(
        HiveBoxes.customers,
        customer.id,
        model,
      );
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteCustomer(String id) async {
    return await _localSource.delete(HiveBoxes.customers, id);
  }

  @override
  Future<Result<List<Customer>>> searchCustomers(String query) async {
    final lowerQuery = query.toLowerCase();
    final result = await _localSource.query<CustomerModel>(
      HiveBoxes.customers,
      (model) =>
          model.name.toLowerCase().contains(lowerQuery) ||
          model.email.toLowerCase().contains(lowerQuery) ||
          (model.phone?.contains(lowerQuery) ?? false),
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }
}
