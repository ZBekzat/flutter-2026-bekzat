import '../../core/api/api_exception.dart';
import '../../core/api/api_client.dart';
import 'user.dart';
import 'users_cache.dart';

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, {UsersCache? cache}) : _cache = cache;
  final ApiClient _api;
  final UsersCache? _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = (await _api.getUsers()).map(User.fromJson).toList();
      await _cache?.save(fresh);
      return UsersResult(items: fresh, fromCache: false);
    } on TypeError catch (error) {
      final message = error.toString();
      if (message.contains("type 'double' is not a subtype of type 'String'")) {
        throw BadResponseException('users: lat is not a String');
      }
      throw BadResponseException('users: invalid response');
    } on NoConnectionException {
      final saved = await _cache?.load();
      if (saved == null) rethrow;
      return UsersResult(items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async => (await getAll()).items.firstWhere((u) => u.id == id);

  @override
  Future<User> create(User draft) async => draft;
}

class UsersResult {
  const UsersResult({required this.items, required this.fromCache});
  final List<User> items;
  final bool fromCache;
}
