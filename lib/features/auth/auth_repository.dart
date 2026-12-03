import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';

abstract interface class AuthRepository {
  Future<String> signIn(String username, String password);
}

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this.api);
  final ApiClient api;

  @override
  Future<String> signIn(String username, String password) async {
    final response = await api.post('/auth/login', {
      'username': username,
      'password': password,
    }, hostOverride: 'dummyjson.com') as Map<String, dynamic>;
    final token = response['accessToken'] as String?;
    if (token == null || token.isEmpty) {
      throw const BadResponseException(
        'Login response did not contain an access token.',
      );
    }
    return token;
  }
}

class FakeAuthRepository implements AuthRepository {
  bool fail = false;
  @override
  Future<String> signIn(String username, String password) async {
    if (fail) throw const NoConnectionException();
    if (username.trim().isEmpty || password.length < 4) {
      throw const ValidationException(
        'Enter a username and a password of at least four characters.',
      );
    }
    return 'local-demo-session';
  }
}
