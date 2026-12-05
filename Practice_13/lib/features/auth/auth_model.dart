import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {required String? initialToken})
    : _token = initialToken;

  final SecureStore _store;
  String? _token;
  bool _busy = false;

  bool get signedIn => _token != null;
  bool get busy => _busy;
  String? get debugToken => kDebugMode ? _token : null;

  Future<void> login(String email, String password) async {
    _busy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (password.length < 8) {
        throw const FormatException('Password must be at least 8 characters.');
      }
      final token = 'tok_${email.hashCode}';
      await _store.saveToken(token);
      _token = token;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
