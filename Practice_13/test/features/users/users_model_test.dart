import 'package:flutter_test/flutter_test.dart';
import 'package:users_app/core/api/no_connection_exception.dart';
import 'package:users_app/features/users/users_model.dart';
import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test('loads fake users', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();
      expect(model.items.length, 2);
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });
    test('reports offline failure', () async {
      final model = UsersModel(FakeUserRepository(fail: true));
      await model.load();
      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });
  });
}
