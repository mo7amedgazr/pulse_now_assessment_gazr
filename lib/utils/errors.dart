/// Custom error classes for comprehensive error handling.

/// Base class for all app errors.
abstract class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

/// API-related exception.
class ApiException extends AppException {
  ApiException(String message) : super(message);
}

/// Network-related exception.
class NetworkException extends AppException {
  NetworkException(String message) : super(message);
}

/// WebSocket-related exception.
class WebSocketException extends AppException {
  WebSocketException(String message) : super(message);
}

/// Data parsing/validation exception.
class DataFormatException extends AppException {
  DataFormatException(String message) : super(message);
}
