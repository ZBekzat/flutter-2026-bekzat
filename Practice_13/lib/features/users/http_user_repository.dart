import '../../core/api/api_client.dart';
import '../../core/api/bad_response_exception.dart';
import '../../core/api/no_connection_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';
import 'users_result.dart';

typedef HttpUserRepository = _HttpUsersRepository;

class _HttpUsersRepository implements UserRepository {
  _HttpUsersRepository(this._api, {UsersCache? cache}) : _cache = cache;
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
        throw const BadResponseException('users: lat is not a String');
      }
      throw const BadResponseException('users: invalid response');
    } on NoConnectionException {
      final saved = await _cache?.load();
      if (saved == null) rethrow;
      return UsersResult(items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async =>
      (await getAll()).items.firstWhere((u) => u.id == id);
  @override
  Future<User> create(User draft) async => draft;
}
