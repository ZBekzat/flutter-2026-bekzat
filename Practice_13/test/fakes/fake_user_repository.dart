import 'package:users_app/core/api/no_connection_exception.dart';
import 'package:users_app/features/users/address.dart';
import 'package:users_app/features/users/geo.dart';
import 'package:users_app/features/users/user.dart';
import 'package:users_app/features/users/user_repository.dart';
import 'package:users_app/features/users/users_result.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});
  final bool fail;
  Duration delay;
  static const _users = [
    User(
      id: 1,
      name: 'Alex Johnson',
      email: 'alex@example.com',
      phone: '+1 555 0101',
      website: 'alex.example.com',
      address: Address(city: 'New York', geo: Geo(lat: -37.3159, lng: 81.1496)),
    ),
    User(
      id: 2,
      name: 'Sam Lee',
      email: 'sam@example.com',
      phone: '+1 555 0102',
      website: 'sam.example.com',
      address: Address(city: 'Almaty', geo: Geo(lat: 43.2389, lng: 76.8897)),
    ),
  ];

  @override
  Future<UsersResult> getAll() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
    return const UsersResult(items: _users, fromCache: false);
  }

  @override
  Future<User> getById(int id) async =>
      _users.firstWhere((user) => user.id == id);
  @override
  Future<User> create(User draft) async => draft;
}
