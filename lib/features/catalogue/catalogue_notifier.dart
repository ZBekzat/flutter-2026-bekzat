import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_book.dart';
import 'catalogue_repository.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this.repository);
  final CatalogueRepository repository;
  bool _disposed = false;
  int _generation = 0;
  List<CatalogueBook> items = const [];
  bool loading = false;
  bool stale = false;
  String? error;
  String query = '';
  Future<void> load([String? search]) async {
    query = search ?? query;
    final generation = ++_generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await repository.search(query);
      if (_disposed || generation != _generation) return;
      items = result.items;
      stale = result.stale;
    } on NoConnectionException {
      if (!_disposed && generation == _generation) {
        error = 'Offline and no saved catalogue results are available.';
        stale = false;
      }
    } on UnauthorizedException catch (e) {
      if (!_disposed && generation == _generation) error = e.message;
    } on NotFoundException catch (e) {
      if (!_disposed && generation == _generation) error = e.message;
    } on ValidationException catch (e) {
      if (!_disposed && generation == _generation) error = e.message;
    } on ServerException catch (e) {
      if (!_disposed && generation == _generation) error = e.message;
    } on BadResponseException catch (e) {
      if (!_disposed && generation == _generation) error = e.message;
    } finally {
      if (!_disposed && generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
