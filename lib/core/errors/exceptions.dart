/// Exceptions are thrown in the data layer (data sources) and caught by
/// repository implementations, which convert them into [Failure]s.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a remote server returns an error response.
class ServerException extends AppException {
  const ServerException([super.message = 'Server error', this.statusCode]);

  final int? statusCode;
}

/// Thrown when there is no network connection.
class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

/// Thrown when a request or check takes too long.
class TimeoutException extends AppException {
  const TimeoutException([super.message = 'Request timed out']);
}

/// Thrown when reading from or writing to local storage fails.
class CacheException extends AppException {
  const CacheException([super.message = 'Cache error']);
}

/// Thrown when a required permission (e.g. location for Wi-Fi info) is denied.
class PermissionException extends AppException {
  const PermissionException([super.message = 'Permission denied']);
}
