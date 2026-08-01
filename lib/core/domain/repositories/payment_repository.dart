import '../../errors/result.dart';
import '../entities/payment.dart';

abstract interface class PaymentRepository {
  Future<Result<List<Payment>>> getPayments();

  Future<Result<List<Payment>>> getPaymentsByDue(String dueId);

  Future<Result<List<Payment>>> getPaymentsByCustomer(String customerId);

  Future<Result<Payment?>> getPayment(String id);

  Future<Result<void>> savePayment(Payment payment);

  Future<Result<void>> deletePayment(String id);
}
