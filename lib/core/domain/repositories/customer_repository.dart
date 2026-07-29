import '../../errors/result.dart';
import '../entities/customer.dart';

abstract interface class CustomerRepository {
  Future<Result<List<Customer>>> getCustomers();

  Future<Result<Customer?>> getCustomer(String id);

  Future<Result<void>> saveCustomer(Customer customer);

  Future<Result<void>> deleteCustomer(String id);

  Future<Result<List<Customer>>> searchCustomers(String query);
}
