import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this.store, this.repository, {required this.token});
  final SecureStore store;
  final AuthRepository repository;
  String? token;
  bool loading = false;
  String? error;

  bool get signedIn => token != null;

  Future<void> signIn(String username, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await repository.signIn(username.trim(), password);
      token = result;
      await store.writeToken(result);
    } on NoConnectionException catch (exception) {
      error = exception.message;
    } on UnauthorizedException catch (exception) {
      error = exception.message;
    } on NotFoundException catch (exception) {
      error = exception.message;
    } on ValidationException catch (exception) {
      error = exception.message;
    } on ServerException catch (exception) {
      error = exception.message;
    } on BadResponseException catch (exception) {
      error = exception.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await store.deleteToken();
    token = null;
    notifyListeners();
  }
}
