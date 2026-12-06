import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../features/users/user.dart';
import 'storage/secure_store.dart';

class ApiClient {
  ApiClient(this._client, this._store, {required this.host});

  final http.Client _client;
  final SecureStore _store;
  String host;

  Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      final token = await _store.readToken();
      final response = await _client
          .get(
            Uri.https(host, '/users'),
            headers: {
              'Accept': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) throw const NoConnectionException();
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (error) {
      if (error is http.ClientException ||
          error is SocketException ||
          error is TimeoutException) {
        throw const NoConnectionException();
      }
      rethrow;
    }
  }
}
