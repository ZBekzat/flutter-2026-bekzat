import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/auth/auth_notifier.dart';
import 'package:reading_tracker/features/auth/auth_repository.dart';
import 'package:reading_tracker/features/catalogue/catalogue_book.dart';
import 'package:reading_tracker/features/catalogue/catalogue_notifier.dart';
import 'package:reading_tracker/features/catalogue/catalogue_repository.dart';
import 'package:reading_tracker/features/catalogue/catalogue_screen.dart';
import 'package:reading_tracker/features/collection/collection_notifier.dart';
import 'package:reading_tracker/features/collection/collection_repository.dart';
import 'package:reading_tracker/features/collection/reading_item.dart';
import 'package:reading_tracker/features/collection/collection_screen.dart';

class TestSecureStore extends SecureStore {
  String? saved;
  @override
  Future<String?> readToken() async => 'test-token';
  @override
  Future<void> writeToken(String token) async {
    saved = token;
  }

  @override
  Future<void> deleteToken() async {
    saved = null;
  }
}

void main() {
  test('catalogue JSON round trip retains nested author', () {
    const original = CatalogueBook(
      key: '/works/1',
      title: 'A Book',
      author: CatalogueAuthor(name: 'A Writer'),
      year: 2000,
    );
    final parsed = CatalogueBook.fromJson(original.toJson());
    expect(parsed.author.name, 'A Writer');
    expect(parsed.toJson()['title'], original.title);
  });

  test('catalogue accepts absent optional data', () {
    final book = CatalogueBook.fromJson({'title': 'Unknown'});
    expect(book.year, isNull);
    expect(book.author.name, 'Unknown author');
  });

  test('catalogue parser rejects a field with the wrong JSON type', () {
    expect(
      () => CatalogueBook.fromJson({'title': 42}),
      throwsA(isA<TypeError>()),
    );
  });

  test('collection JSON round trip keeps dates and derived progress', () {
    final item = ReadingItem(
      id: 'b1',
      title: 'Read',
      author: 'Me',
      totalPages: 100,
      pagesRead: 30,
      dateAdded: DateTime(2026, 1, 2),
    );
    final result = ReadingItem.fromJson(item.toJson());
    expect(result.dateAdded, item.dateAdded);
    expect(result.progress, 0.3);
    expect(result.pagesRemaining, 70);
  });

  test('collection parser rejects a wrong field type', () {
    expect(
      () => ReadingItem.fromJson({'title': 42}),
      throwsA(isA<TypeError>()),
    );
  });

  test(
    'catalogue repository adds resource and field context to cast errors',
    () async {
      final api = ApiClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'docs': [
                {'title': 42},
              ],
            }),
            200,
          ),
        ),
        host: 'example.com',
        secureStore: TestSecureStore(),
      );
      await expectLater(
        HttpCatalogueRepository(api).search('book'),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('Catalogue field "title"'),
          ),
        ),
      );
    },
  );

  test(
    'collection repository adds resource and field context to cast errors',
    () async {
      final api = ApiClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode([
              {'id': 'b1', 'title': 42},
            ]),
            200,
          ),
        ),
        host: 'example.com',
        secureStore: TestSecureStore(),
      );
      await expectLater(
        HttpCollectionRepository(api, 'example.com').getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('Collection field "title"'),
          ),
        ),
      );
    },
  );

  test(
    'fake collection creates, reads, updates and deletes deterministically',
    () async {
      final repo = FakeCollectionRepository();
      final created = await repo.create(
        const ReadingItem(title: 'New', author: 'Author'),
      );
      expect((await repo.getById(created.id!)).title, 'New');
      final updated = await repo.update(created.copyWith(status: 'Reading'));
      expect(updated.status, 'Reading');
      await repo.delete(created.id!);
      expect(
        (await repo.getAll()).any((item) => item.id == created.id),
        isFalse,
      );
    },
  );

  test('fake collection can simulate no connection', () async {
    final repo = FakeCollectionRepository()..fail = true;
    expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test('catalogue notifier publishes fake data', () async {
    final model = CatalogueNotifier(FakeCatalogueRepository());
    await model.load();
    expect(model.items, isNotEmpty);
    expect(model.error, isNull);
  });

  test('collection notifier reports no connection', () async {
    final repo = FakeCollectionRepository()..fail = true;
    final model = CollectionNotifier(repo);
    await model.load();
    expect(model.error, contains('No connection'));
  });

  test('auth notifier stores a fake token after successful sign in', () async {
    final store = TestSecureStore();
    final notifier = AuthNotifier(store, FakeAuthRepository(), token: null);
    await notifier.signIn('reader', 'password');
    expect(notifier.signedIn, isTrue);
    expect(store.saved, 'local-demo-session');
  });

  test('auth notifier maps fake network failures to visible state', () async {
    final store = TestSecureStore();
    final repository = FakeAuthRepository()..fail = true;
    final notifier = AuthNotifier(store, repository, token: null);
    await notifier.signIn('reader', 'password');
    expect(notifier.error, contains('connection'));
    expect(notifier.signedIn, isFalse);
  });

  test('API client maps 404 to NotFoundException', () async {
    final api = ApiClient(
      MockClient((_) async => http.Response('{}', 404)),
      host: 'example.com',
      secureStore: TestSecureStore(),
    );
    expect(api.get('/books'), throwsA(isA<NotFoundException>()));
  });

  test('API client maps 401 to UnauthorizedException', () async {
    final api = ApiClient(
      MockClient((_) async => http.Response('{}', 401)),
      host: 'example.com',
      secureStore: TestSecureStore(),
    );
    expect(api.get('/books'), throwsA(isA<UnauthorizedException>()));
  });

  test('API client maps 500 to ServerException', () async {
    final api = ApiClient(
      MockClient((_) async => http.Response('{}', 500)),
      host: 'example.com',
      secureStore: TestSecureStore(),
    );
    expect(api.get('/books'), throwsA(isA<ServerException>()));
  });

  test('API client enforces an endpoint-specific success status', () async {
    final api = ApiClient(
      MockClient((_) async => http.Response('{}', 200)),
      host: 'example.com',
      secureStore: TestSecureStore(),
    );
    expect(
      api.post('/books', {}, expectedStatuses: {201}),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('API client maps socket failures to NoConnectionException', () async {
    final api = ApiClient(
      MockClient((_) async => throw const SocketException('offline')),
      host: 'example.com',
      secureStore: TestSecureStore(),
    );
    expect(api.get('/books'), throwsA(isA<NoConnectionException>()));
  });

  test(
    'API client maps a non-answering request to NoConnectionException',
    () async {
      final hanging = Completer<http.Response>();
      final api = ApiClient(
        MockClient((_) => hanging.future),
        host: 'example.com',
        secureStore: TestSecureStore(),
        timeout: const Duration(milliseconds: 15),
      );
      expect(api.get('/books'), throwsA(isA<NoConnectionException>()));
    },
  );

  test('API client sends JSON and bearer headers', () async {
    http.Request? received;
    final api = ApiClient(
      MockClient((request) async {
        received = request;
        return http.Response(jsonEncode({'ok': true}), 200);
      }),
      host: 'example.com',
      secureStore: TestSecureStore(),
    );
    await api.post('/books', {'title': 'Book'}, authenticated: true);
    expect(received!.headers['authorization'], 'Bearer test-token');
    expect(received!.headers['content-type'], contains('application/json'));
  });

  test('API client maps malformed JSON to BadResponseException', () async {
    final api = ApiClient(
      MockClient((_) async => http.Response('{', 200)),
      host: 'example.com',
      secureStore: TestSecureStore(),
    );
    expect(api.get('/books'), throwsA(isA<BadResponseException>()));
  });

  testWidgets('catalogue error state retry calls repository again', (
    tester,
  ) async {
    final repository = _RetryCatalogueRepository();
    final notifier = CatalogueNotifier(repository);
    await notifier.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
  });

  testWidgets('collection error state retry calls repository again', (
    tester,
  ) async {
    final repository = _RetryCollectionRepository();
    final notifier = CollectionNotifier(repository);
    await notifier.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
  });
}

class _RetryCatalogueRepository implements CatalogueRepository {
  int calls = 0;
  @override
  Future<CatalogueResult> search(String query) async {
    calls++;
    throw const NoConnectionException();
  }
}

class _RetryCollectionRepository implements CollectionRepository {
  int calls = 0;
  @override
  Future<List<ReadingItem>> getAll() async {
    calls++;
    throw const NoConnectionException();
  }

  @override
  Future<ReadingItem> getById(String id) => throw const NoConnectionException();
  @override
  Future<ReadingItem> create(ReadingItem item) =>
      throw const NoConnectionException();
  @override
  Future<ReadingItem> update(ReadingItem item) =>
      throw const NoConnectionException();
  @override
  Future<void> delete(String id) => throw const NoConnectionException();
}
