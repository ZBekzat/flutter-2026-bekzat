import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'reading_item.dart';

abstract interface class CollectionRepository {
  Future<List<ReadingItem>> getAll();
  Future<ReadingItem> getById(String id);
  Future<ReadingItem> create(ReadingItem item);
  Future<ReadingItem> update(ReadingItem item);
  Future<void> delete(String id);
}

class HttpCollectionRepository implements CollectionRepository {
  HttpCollectionRepository(this.api, this.host);
  final ApiClient api;
  final String host;
  ReadingItem _parse(dynamic json) {
    try {
      return ReadingItem.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      final fields = json is Map<String, dynamic>
          ? json
          : const <String, dynamic>{};
      final field =
          fields.entries
              .where(
                (entry) =>
                    entry.value != null &&
                    switch (entry.key) {
                      'title' ||
                      'author' ||
                      'description' ||
                      'status' ||
                      'review' ||
                      'dateAdded' => entry.value is! String,
                      'totalPages' ||
                      'pagesRead' ||
                      'rating' => entry.value is! num,
                      _ => false,
                    },
              )
              .firstOrNull
              ?.key ??
          'item';
      throw BadResponseException(
        'Collection field "$field" has an invalid type: $e',
      );
    } on FormatException catch (e) {
      throw BadResponseException('Collection item date is invalid: $e');
    }
  }

  @override
  Future<List<ReadingItem>> getAll() async {
    try {
      final data = await api.get(
        '/books',
        hostOverride: host,
        authenticated: true,
      );
      return (data as List<dynamic>).map(_parse).toList(growable: false);
    } on TypeError catch (e) {
      throw BadResponseException('Collection response is invalid: $e');
    }
  }

  @override
  Future<ReadingItem> getById(String id) async => _parse(
    await api.get('/books/$id', hostOverride: host, authenticated: true),
  );
  @override
  Future<ReadingItem> create(ReadingItem item) async => _parse(
    await api.post(
      '/books',
      item.toJson()..remove('id'),
      hostOverride: host,
      authenticated: true,
      expectedStatuses: {201},
    ),
  );
  @override
  Future<ReadingItem> update(ReadingItem item) async => _parse(
    await api.put(
      '/books/${item.id}',
      item.toJson(),
      hostOverride: host,
      authenticated: true,
      expectedStatuses: {200},
    ),
  );
  @override
  Future<void> delete(String id) => api.delete(
    '/books/$id',
    hostOverride: host,
    authenticated: true,
    expectedStatuses: {200, 204},
  );
}

class FakeCollectionRepository implements CollectionRepository {
  FakeCollectionRepository()
    : _items = [
        ReadingItem(
          id: '1',
          title: 'The Design of Everyday Things',
          author: 'Don Norman',
          status: 'Reading',
          totalPages: 368,
          pagesRead: 120,
          rating: 4,
          dateAdded: DateTime(2026, 1, 10),
        ),
        ReadingItem(
          id: '2',
          title: 'Atomic Habits',
          author: 'James Clear',
          status: 'Want to read',
          totalPages: 320,
          dateAdded: DateTime(2026, 2, 3),
        ),
      ];
  final List<ReadingItem> _items;
  bool fail = false;
  int _next = 3;
  void _check() {
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<ReadingItem>> getAll() async {
    _check();
    return List.unmodifiable(_items);
  }

  @override
  Future<ReadingItem> getById(String id) async {
    _check();
    return _items.firstWhere((e) => e.id == id);
  }

  @override
  Future<ReadingItem> create(ReadingItem item) async {
    _check();
    final saved = item.copyWith(id: '${_next++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<ReadingItem> update(ReadingItem item) async {
    _check();
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i < 0) throw const NotFoundException();
    _items[i] = item;
    return item;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    _items.removeWhere((e) => e.id == id);
  }
}
