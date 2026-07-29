import '../errors/result.dart';

abstract interface class UseCase<SuccessType, Params> {
  Future<Result<SuccessType>> call(Params params);
}

abstract interface class StreamUseCase<SuccessType, Params> {
  Stream<Result<SuccessType>> call(Params params);
}

final class NoParams {
  const NoParams();
}
