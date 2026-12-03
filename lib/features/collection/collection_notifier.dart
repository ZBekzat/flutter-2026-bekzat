import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'collection_repository.dart';
import 'reading_item.dart';

class CollectionNotifier extends ChangeNotifier {
  CollectionNotifier(this.repository);
  final CollectionRepository repository;
  bool _disposed = false;
  List<ReadingItem> items = const [];
  bool loading = false;
  String? error;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final fresh = await repository.getAll();
      if (!_disposed) items = fresh;
    } on NoConnectionException {
      if (!_disposed) error = 'No connection. Check your internet and retry.';
    } on UnauthorizedException catch (e) {
      if (!_disposed) error = e.message;
    } on NotFoundException catch (e) {
      if (!_disposed) error = e.message;
    } on ValidationException catch (e) {
      if (!_disposed) error = e.message;
    } on ServerException catch (e) {
      if (!_disposed) error = e.message;
    } on BadResponseException catch (e) {
      if (!_disposed) error = e.message;
    } finally {
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<ReadingItem?> save(ReadingItem item) async {
    try {
      final saved = item.id == null
          ? await repository.create(item)
          : await repository.update(item);
      await load();
      return saved;
    } on ApiException catch (e) {
      if (!_disposed) {
        error = e.message;
        notifyListeners();
      }
      return null;
    }
  }

  Future<void> remove(String id) async {
    try {
      await repository.delete(id);
      await load();
    } on ApiException catch (e) {
      if (!_disposed) {
        error = e.message;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
