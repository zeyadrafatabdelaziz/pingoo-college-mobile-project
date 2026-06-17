/// Base API Exception
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Unauthorized Exception (401)
class UnauthorizedException extends ApiException {
  UnauthorizedException(String message) : super(message, 401);
}

/// Network Exception
class NetworkException extends ApiException {
  NetworkException(super.message);
}

/// Server Exception (5xx)
class ServerException extends ApiException {
  ServerException(super.message);
}

/// Not Found Exception (404)
class NotFoundException extends ApiException {
  NotFoundException(String message) : super(message, 404);
}

/// Validation Exception (400)
class ValidationException extends ApiException {
  ValidationException(String message) : super(message, 400);
}
