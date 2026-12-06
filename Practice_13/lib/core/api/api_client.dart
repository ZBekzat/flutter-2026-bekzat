import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'bad_response_exception.dart';
import 'no_connection_exception.dart';
import 'not_found_exception.dart';
import 'server_exception.dart';
import '../storage/secure_store.dart';

class ApiClient {
  ApiClient({required this.host, http.Client? client, SecureStore? store})
    : _client = client ?? http.Client(),
      _store = store;
  final http.Client _client;
  final SecureStore? _store;
  String host;

  Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      final token = await _store?.readToken();
      final response = await _client
          .get(
            Uri.https(host, '/users'),
            headers: {
              'Accept': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode == 404) throw const NotFoundException();
      if (response.statusCode >= 500) throw const ServerException();
      if (response.statusCode != 200) {
        throw const BadResponseException('users: unexpected status');
      }
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } on ApiException {
      rethrow;
    } on http.ClientException catch (error, stack) {
      log('User request failed', error: error, stackTrace: stack);
      throw const NoConnectionException();
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on FormatException {
      throw const BadResponseException('users: malformed JSON');
    }
  }
}
