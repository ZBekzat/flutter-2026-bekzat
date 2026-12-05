sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection');
}

class NotFoundException extends ApiException {
  const NotFoundException() : super('Not found');
}

class ServerException extends ApiException {
  const ServerException() : super('Server error');
}

class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
