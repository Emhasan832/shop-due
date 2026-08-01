import '../../core/domain/entities/payment.dart';
import '../../core/domain/repositories/payment_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../datasources/local/hive_boxes.dart';
import '../datasources/local/hive_local_source.dart';
import '../models/payment_model.dart';

final class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl({HiveLocalSource? localSource})
      : _localSource = localSource ?? HiveLocalSource.instance;

  final HiveLocalSource _localSource;

  @override
  Future<Result<List<Payment>>> getPayments() async {
    final result = await _localSource.getAll<PaymentModel>(HiveBoxes.payments);
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<List<Payment>>> getPaymentsByDue(String dueId) async {
    final result = await _localSource.query<PaymentModel>(
      HiveBoxes.payments,
      (model) => model.dueId == dueId,
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<List<Payment>>> getPaymentsByCustomer(
    String customerId,
  ) async {
    final result = await _localSource.query<PaymentModel>(
      HiveBoxes.payments,
      (model) => model.customerId == customerId,
    );
    return result.fold(
      (models) => Success(models.map((m) => m.toEntity()).toList()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<Payment?>> getPayment(String id) async {
    final result = await _localSource.get<PaymentModel>(HiveBoxes.payments, id);
    return result.fold(
      (model) => Success(model?.toEntity()),
      (failure) => Error(failure),
    );
  }

  @override
  Future<Result<void>> savePayment(Payment payment) async {
    try {
      final model = PaymentModel.fromEntity(payment);
      return await _localSource.put(
        HiveBoxes.payments,
        payment.id,
        model,
      );
    } catch (e) {
      return Error(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deletePayment(String id) async {
    return await _localSource.delete(HiveBoxes.payments, id);
  }
}
