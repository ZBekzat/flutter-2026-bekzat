import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'catalogue_book.dart';

abstract interface class CatalogueRepository {
  Future<CatalogueResult> search(String query);
}

class CatalogueResult {
  const CatalogueResult(this.items, {this.stale = false});
  final List<CatalogueBook> items;
  final bool stale;
}

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this.api);
  final ApiClient api;
  @override
  Future<CatalogueResult> search(String query) async {
    try {
      final payload = await api.get(
        '/search.json',
        query: {
          'q': query.isEmpty ? 'classic literature' : query,
          'limit': '24',
        },
      );
      final docs = (payload as Map<String, dynamic>)['docs'] as List<dynamic>;
      final books = docs
          .map((row) => _parse(row as Map<String, dynamic>))
          .toList(growable: false);
      await _save(query, books);
      return CatalogueResult(books);
    } on NoConnectionException {
      final cached = await _load(query);
      if (cached == null) rethrow;
      return CatalogueResult(cached, stale: true);
    }
  }

  CatalogueBook _parse(Map<String, dynamic> json) {
    try {
      return CatalogueBook.fromJson(json);
    } on TypeError catch (error) {
      final field = _invalidField(json);
      throw BadResponseException(
        'Catalogue field "$field" has an invalid type: $error',
      );
    } on FormatException catch (error) {
      throw BadResponseException('Catalogue data could not be parsed: $error');
    }
  }

  String _invalidField(Map<String, dynamic> json) {
    if (json['key'] != null && json['key'] is! String) return 'key';
    if (json['title'] != null && json['title'] is! String) return 'title';
    if (json['author_name'] != null && json['author_name'] is! List) {
      return 'author_name';
    }
    if (json['author'] != null && json['author'] is! Map) return 'author';
    if (json['first_publish_year'] != null &&
        json['first_publish_year'] is! num) {
      return 'first_publish_year';
    }
    if (json['cover_i'] != null && json['cover_i'] is! num) return 'cover_i';
    if (json['subject'] != null && json['subject'] is! List) return 'subject';
    return 'nested catalogue data';
  }

  Future<File> _cacheFile(String query) async {
    final dir = await getApplicationDocumentsDirectory();
    final safe = base64Url.encode(utf8.encode(query));
    return File('${dir.path}${Platform.pathSeparator}catalogue_$safe.json');
  }

  Future<void> _save(String query, List<CatalogueBook> books) async =>
      (await _cacheFile(query))
          .writeAsString(jsonEncode(books.map((b) => b.toJson()).toList()));
  Future<List<CatalogueBook>?> _load(String query) async {
    final file = await _cacheFile(query);
    if (!await file.exists()) return null;
    try {
      final rows = jsonDecode(await file.readAsString()) as List<dynamic>;
      return rows
          .map((e) => CatalogueBook.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}

class FakeCatalogueRepository implements CatalogueRepository {
  bool fail = false;
  @override
  Future<CatalogueResult> search(String query) async {
    if (fail) throw const NoConnectionException();
    final data = const [
      CatalogueBook(
        key: '/works/OL82563W',
        title: 'Pride and Prejudice',
        author: CatalogueAuthor(name: 'Jane Austen'),
        year: 1813,
        subjects: ['Fiction', 'Romance'],
      ),
      CatalogueBook(
        key: '/works/OL262758W',
        title: 'The Hobbit',
        author: CatalogueAuthor(name: 'J. R. R. Tolkien'),
        year: 1937,
        subjects: ['Fantasy'],
      ),
      CatalogueBook(
        key: '/works/OL15358818W',
        title: 'Little Women',
        author: CatalogueAuthor(name: 'Louisa May Alcott'),
        year: 1868,
        subjects: ['Family', 'Fiction'],
      ),
    ];
    return CatalogueResult(
      query.isEmpty
          ? data
          : data
                .where(
                  (b) =>
                      b.title.toLowerCase().contains(query.toLowerCase()) ||
                      b.author.name.toLowerCase().contains(query.toLowerCase()),
                )
                .toList(),
    );
  }
}
