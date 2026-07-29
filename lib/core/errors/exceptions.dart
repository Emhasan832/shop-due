abstract interface class AppException implements Exception {
  String get message;
  int? get code;
}

final class ServerException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const ServerException({required this.message, this.code});

  @override
  String toString() => 'ServerException($code): $message';
}

final class CacheException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const CacheException({required this.message, this.code});

  @override
  String toString() => 'CacheException: $message';
}

final class NetworkException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const NetworkException({required this.message, this.code});

  @override
  String toString() => 'NetworkException: $message';
}

final class AuthException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const AuthException({required this.message, this.code});

  @override
  String toString() => 'AuthException($code): $message';
}

final class ValidationException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  final Map<String, String>? errors;

  const ValidationException({required this.message, this.code, this.errors});

  @override
  String toString() => 'ValidationException($code): $message';
}

final class NotFoundException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const NotFoundException({required this.message, this.code});

  @override
  String toString() => 'NotFoundException($code): $message';
}

final class TimeoutException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const TimeoutException({required this.message, this.code});

  @override
  String toString() => 'TimeoutException: $message';
}

final class PermissionException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const PermissionException({required this.message, this.code});

  @override
  String toString() => 'PermissionException: $message';
}

final class UnknownException implements AppException {
  @override
  final String message;
  @override
  final int? code;

  const UnknownException({required this.message, this.code});

  @override
  String toString() => 'UnknownException: $message';
}
