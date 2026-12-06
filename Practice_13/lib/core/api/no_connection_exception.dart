import 'api_exception.dart';

class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection');
}
