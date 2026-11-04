import 'package:flutter/foundation.dart';

import 'book.dart';

class Cart extends ChangeNotifier {
  Map<Book, int> _items = {};

  Map<Book, int> get items => Map.unmodifiable(_items);
  int get count => _items.length;
  int get totalItems =>
      _items.values.fold(0, (sum, quantity) => sum + quantity);
  double get total => _items.entries.fold(
        0,
        (sum, entry) => sum + entry.key.price * entry.value,
      );

  int qtyOf(Book book) => _items[book] ?? 0;

  /// Adds a new distinct book. Returns false when it is already in the cart.
  bool add(Book book) {
    if (_items.containsKey(book)) return false;
    _items = {..._items, book: 1};
    notifyListeners();
    return true;
  }

  /// Increases the quantity for a book, adding it at quantity one if absent.
  void increment(Book book) {
    _items = {..._items, book: qtyOf(book) + 1};
    notifyListeners();
  }

  void remove(Book book) {
    if (!_items.containsKey(book)) return;
    final next = {..._items}..remove(book);
    _items = next;
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items = {};
    notifyListeners();
  }
}
