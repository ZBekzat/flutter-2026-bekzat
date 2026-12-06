import 'package:flutter_test/flutter_test.dart';
import 'package:users_app/features/users/geo.dart';
import 'package:users_app/features/users/user.dart';

void main() {
  group('User.fromJson', () {
    const valid = <String, dynamic>{
      'id': 1,
      'name': 'Leanne Graham',
      'email': 'leanne@example.com',
      'phone': '1',
      'website': 'hildegard.org',
      'address': {
        'city': 'Gwenborough',
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
    };
    test('parses name, city and numeric latitude', () {
      final user = User.fromJson(valid);
      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
    });
    test('rejects an id encoded as a string', () {
      final invalid = {...valid, 'id': '1'};
      expect(() => User.fromJson(invalid), throwsA(isA<TypeError>()));
    });
    test('rejects the numeric latitude contract violation', () {
      final address = Map<String, dynamic>.from(valid['address'] as Map)
        ..['geo'] = {'lat': -37.3159, 'lng': '81.1496'};
      expect(
        () => Geo.fromJson(address['geo'] as Map<String, dynamic>),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
