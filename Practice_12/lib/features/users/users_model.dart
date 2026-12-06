import 'package:flutter/foundation.dart';

import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repository);

  final UsersRepository _repository;
  List<User> items = const [];
  bool fromCache = false;
  bool loading = false;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on NoConnectionException {
      error = 'No connection and no saved user list is available.';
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
