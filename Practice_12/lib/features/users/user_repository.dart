import '../../core/api_client.dart';
import 'user.dart';
import 'users_cache.dart';

abstract interface class UsersRepository {
  Future<UsersResult> getAll();
}

class UserRepository implements UsersRepository {
  UserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = (await _api.getUsers()).map(User.fromJson).toList();
      await _cache.save(fresh);
      return UsersResult(items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return UsersResult(items: saved, fromCache: true);
    }
  }
}

class FakeUserRepository implements UsersRepository {
  @override
  Future<UsersResult> getAll() async => UsersResult(
    items: const [
      User(
        id: 1,
        name: 'Alex Johnson',
        email: 'alex@example.com',
        phone: '+1 555 0101',
        website: 'alex.example.com',
        city: 'New York',
      ),
      User(
        id: 2,
        name: 'Sam Lee',
        email: 'sam@example.com',
        phone: '+1 555 0102',
        website: 'sam.example.com',
        city: 'Almaty',
      ),
    ],
    fromCache: false,
  );
}
