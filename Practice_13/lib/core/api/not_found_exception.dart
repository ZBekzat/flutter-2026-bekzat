import 'api_exception.dart';

class NotFoundException extends ApiException {
  const NotFoundException() : super('Not found');
}
