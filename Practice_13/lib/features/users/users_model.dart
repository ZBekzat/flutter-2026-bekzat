import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/no_connection_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repository);

  final UserRepository _repository;
  List<User> items = const [];
  bool fromCache = false;
  bool loading = false;
  Object? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on NoConnectionException catch (exception) {
      error = exception;
      fromCache = false;
    } on ApiException catch (exception) {
      error = exception;
      fromCache = false;
    } catch (_) {
      error = 'Could not load users. Check the connection and retry.';
      fromCache = false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
