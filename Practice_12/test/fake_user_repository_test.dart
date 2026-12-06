import 'package:flutter_test/flutter_test.dart';
import 'package:users_app/features/users/user_repository.dart';

void main() {
  test('fake repository returns two users without network access', () async {
    final result = await FakeUserRepository().getAll();

    expect(result.items, hasLength(2));
    expect(result.items.map((user) => user.name), [
      'Alex Johnson',
      'Sam Lee',
    ]);
    expect(result.fromCache, isFalse);
  });
}
