import 'package:flutter_test/flutter_test.dart';
import 'package:practice_09/models/book.dart';
import 'package:practice_09/models/cart.dart';

void main() {
  const book = Book(
      id: 'a',
      title: 'A',
      author: 'Author',
      price: 10,
      coverColor: 0xFFFFFFFF,
      category: 'Test');
  const other = Book(
      id: 'b',
      title: 'B',
      author: 'Author',
      price: 5,
      coverColor: 0xFFFFFFFF,
      category: 'Test');

  test(
      'model supports distinct adds, quantity, remove, clear and immutable views',
      () {
    final cart = Cart();
    expect(cart.add(book), isTrue);
    expect(cart.add(book), isFalse);
    expect(cart.add(other), isTrue);
    expect(cart.count, 2);
    expect(cart.totalItems, 2);
    expect(cart.total, 15);
    cart.increment(book);
    expect(cart.qtyOf(book), 2);
    expect(cart.total, 25);
    expect(() => cart.items.clear(), throwsUnsupportedError);
    cart.remove(other);
    expect(cart.count, 1);
    cart.clear();
    expect(cart.items, isEmpty);
    cart.dispose();
  });
}
