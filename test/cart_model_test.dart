import 'package:flutter_test/flutter_test.dart';
import 'package:practice_09/models/book.dart';
import 'package:practice_09/models/cart.dart';

void main() {
  const book = Book(id: 'a', title: 'A', author: 'Author', price: 10);
  const other = Book(id: 'b', title: 'B', author: 'Author', price: 5);

  test('model guards duplicates and exposes an immutable list', () {
    final cart = Cart();
    expect(cart.add(book), isTrue);
    expect(cart.add(book), isFalse);
    expect(cart.add(other), isTrue);
    expect(cart.count, 2);
    expect(cart.total, 15);
    expect(() => cart.items.clear(), throwsUnsupportedError);
    cart.remove(other);
    expect(cart.count, 1);
    cart.clear();
    expect(cart.items, isEmpty);
    cart.dispose();
  });
}
