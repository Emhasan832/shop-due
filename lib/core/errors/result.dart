import 'failures.dart';

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);
}

final class Error<T> extends Result<T> {
  final Failure failure;

  const Error(this.failure);
}

extension ResultExtension<T> on Result<T> {
  R fold<R>(R Function(T) onSuccess, R Function(Failure) onError) {
    return switch (this) {
      Success(:final data) => onSuccess(data),
      Error(:final failure) => onError(failure),
    };
  }

  T? get dataOrNull => switch (this) {
        Success(:final data) => data,
        Error() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Success() => null,
        Error(:final failure) => failure,
      };

  T getOrThrow() => switch (this) {
        Success(:final data) => data,
        Error(:final failure) => throw Exception(failure.message),
      };

  T getOrElse(T Function() orElse) => switch (this) {
        Success(:final data) => data,
        Error() => orElse(),
      };
}
