import 'api_exception.dart';

class ServerException extends ApiException {
  const ServerException() : super('Server error');
}
