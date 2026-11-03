# Mobile Development Practice 9 — Put It High, Subscribe Low

## Level 1 — Lift It Up

`Shell` is a `StatefulWidget` above `MaterialApp` and owns the cart. It passes the cart and add/remove callbacks to the two screens. **Constructors modified: 2** (`BooksScreen`, `CartScreen`). **Affected files: 4** (`main.dart`, `books_screen.dart`, `cart_badge.dart`, and the new project `pubspec.yaml`). This implementation is preserved in commit `lifted`.

## Level 2 — A Model With No Widgets

`lib/models/book.dart` and `lib/models/cart.dart` define the book and `ChangeNotifier` cart model. The initial cart stores a private list and exposes only `List.unmodifiable(_items)`. `test/cart_model_test.dart` exercises duplicate protection, totals, removal, clearing, and the immutable view without building Flutter widgets. This intermediate model stage is preserved in Git commit `model-only`.
