import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps authentication secrets in the platform secure storage.
class SecureStore {
  SecureStore({FlutterSecureStorage storage = const FlutterSecureStorage()})
    : _storage = storage;

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) =>
      _storage.write(key: 'token', value: token);

  Future<String?> readToken() => _storage.read(key: 'token');

  Future<void> clear() => _storage.delete(key: 'token');
}
