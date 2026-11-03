# Mobile Development Practice 9 — Put It High, Subscribe Low

## Level 1 — Lift It Up

`Shell` is a `StatefulWidget` above `MaterialApp` and owns the cart. It passes the cart and add/remove callbacks to the two screens. **Constructors modified: 2** (`BooksScreen`, `CartScreen`). **Affected files: 4** (`main.dart`, `books_screen.dart`, `cart_badge.dart`, and the new project `pubspec.yaml`). This implementation is preserved in commit `lifted`.
