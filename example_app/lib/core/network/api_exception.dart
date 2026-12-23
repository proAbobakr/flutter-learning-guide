/// Sealed, like a Kotlin sealed class: `switch` over it must be exhaustive.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class NetworkException extends ApiException {
  const NetworkException() : super('No connection. Check your network.');
}

final class TimeoutApiException extends ApiException {
  const TimeoutApiException() : super('The server took too long to answer.');
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode)
    : super('Request failed (HTTP $statusCode).');

  final int? statusCode;
}
