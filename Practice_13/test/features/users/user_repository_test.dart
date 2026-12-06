import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_app/core/api/api_client.dart';
import 'package:users_app/core/api/bad_response_exception.dart';
import 'package:users_app/core/api/no_connection_exception.dart';
import 'package:users_app/core/api/not_found_exception.dart';
import 'package:users_app/core/api/server_exception.dart';
import 'package:users_app/features/users/http_user_repository.dart';

void main() {
  group('HttpUserRepository', () {
    test('maps HTTP 404', () async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('{"error":"gone"}', 404)),
        host: 'example.test',
      );
      expect(
        () => HttpUserRepository(api).getAll(),
        throwsA(isA<NotFoundException>()),
      );
    });
    test('maps HTTP 500', () async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('oops', 500)),
        host: 'example.test',
      );
      expect(
        () => HttpUserRepository(api).getAll(),
        throwsA(isA<ServerException>()),
      );
    });
    test('maps socket failure', () async {
      final api = ApiClient(
        client: MockClient((_) async => throw const SocketException('down')),
        host: 'example.test',
      );
      expect(
        () => HttpUserRepository(api).getAll(),
        throwsA(isA<NoConnectionException>()),
      );
    });
    test('maps invalid geo response at repository boundary', () async {
      const body =
          '[{"id":1,"name":"bad","address":{"city":"X","geo":{"lat":-37.3159,"lng":"1"}}}]';
      final api = ApiClient(
        client: MockClient((_) async => http.Response(body, 200)),
        host: 'example.test',
      );
      expect(
        () => HttpUserRepository(api).getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.message,
            'message',
            'users: lat is not a String',
          ),
        ),
      );
    });
  });
}
