# Mobile Development Practice 9 — Put It High, Subscribe Low

## Level 1 — Lift It Up

The Level 1 callback-based version is preserved in the Git commit `lifted`. In that version `Shell` was a `StatefulWidget` above `MaterialApp`, owned the cart, and passed the cart and callbacks to both screens. **Constructors modified: 2** (`BooksScreen`, `CartScreen`); **affected implementation files: 3** (`main.dart`, `books_screen.dart`, `cart_badge.dart`). `CartScreen` is defined inside `main.dart`. The project metadata and notes were also included in the snapshot.

## Level 2 — A Model With No Widgets

`model-only` preserves the intermediate UI-free model step: a private list, `List.unmodifiable(_items)`, duplicate prevention, and `ChangeNotifier`; `test/cart_model_test.dart` passed without building widgets. Level 4 then replaces that list with a private `Map<Book, int>` and protects the map with `Map.unmodifiable`. The final `cart.dart` imports Flutter's foundation library and the plain `Book` model only, with no UI dependencies.

## Level 3 — Provider

`ChangeNotifierProvider<Cart>` sits above `MaterialApp`. `Shell` is stateless and no cart values or callbacks pass through screen constructors. The cart screen uses `context.watch<Cart>()` for displayed cart data. Callbacks use `context.read<Cart>()` because they perform actions without subscribing. `CartBadge` uses `context.select<Cart, int>()` to observe only the distinct-book count.

Common mistakes:

- Calling `context.watch<Cart>()` in an event callback/outside a listening build scope throws: `Tried to listen to a value exposed with provider, from outside of the widget tree.` Use `read` in callbacks.
- Using `context.read<Cart>()` for a value shown in a widget does not throw, but does not subscribe; the displayed value can stay stale until some unrelated rebuild. Use `watch`, `select`, or `Consumer` for displayed values.
- Reading `Cart` where no provider is above the widget produces a `ProviderNotFoundException` indicating that the correct `Provider<Cart>` could not be found above that context. Keep the provider above `MaterialApp` so all routes can access it.

## Level 4 — Scope: Select and Consumer

The cart stores quantities in a map. `count` is the number of distinct titles, `totalItems` is the sum of quantities, and `total` multiplies unit prices by quantities. Cart rows show quantity and an increment button. The badge observes only `count`; the order summary uses `Consumer<Cart>` with a const child. Debug prints are in the shell, both screens, badge, rows, and summary.

**Observed rebuild prints from the passing widget tests:** the isolated badge test printed two `CartBadge` rebuilds (initial count 0 and after adding one distinct book); quantity increment printed **0** additional badge rebuilds. In the app flow, a quantity increment printed one `CartScreen` rebuild, one rebuild for each of its two visible rows, and one `CartTotal` rebuild. The badge is only mounted on the Books screen, so it is absent while the Cart screen is active. These are actual `debugPrint` events, not DevTools frame counters. A manual DevTools session can compare the screen's `watch<Cart>()` subscription with the badge's `select<Cart, int>()` subscription in the live running app.

## Level 5 — Logic on the Right Side

The Books action shows `Added` only when `Cart.add` succeeds; a duplicate add returns false and produces no SnackBar. The cart's Clear action asks for confirmation and calls `clear()` only on confirmation, checking `context.mounted` after the dialog await. Search filters title, author, and category in the Books screen.

## Where does it live?

- **Cart state:** `Cart` in the model layer and provided above `MaterialApp`; both screens and the badge need to share it.
- **Search text:** local `BooksScreen` state; it only affects the book list on that screen.
- **Expanded/collapsed total:** local `_CartTotal` state; this is presentation state for one small section.
- **Theme mode:** app-level state above `MaterialApp` or an app settings model provided above it; the selected mode affects the whole app. This assignment uses a single light orange Material 3 theme.


## Verification log

- `dart format .` completed successfully.
- `flutter pub get` completed successfully.
- `flutter analyze` reported: No issues found!
- `flutter test` passed all 3 tests.
- The application launched successfully in Chrome.
- The original six books and their prices in tenge are displayed correctly.
- `screenshot_books.png` shows two distinct books added and the badge displaying 2.
- `screenshot_cart.png` shows the first book with quantity 2, the second book with quantity 1, and the correct total of 11,500 ₸.
- Windows desktop launch was unavailable because the Visual Studio C++ toolchain is not installed.
- Manual DevTools rebuild comparison remains incomplete. The recorded rebuild observations come from Flutter widget test debugPrint output, not DevTools frame measurements.
