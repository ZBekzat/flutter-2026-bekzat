import 'package:flutter/material.dart';

import 'books_screen.dart';

void main() => runApp(const Shell());

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final List<Book> _cart = [];
  int _tab = 0;

  void _add(Book book) {
    if (_cart.contains(book)) return;
    setState(() => _cart.add(book));
  }

  void _remove(Book book) => setState(() => _cart.remove(book));

  @override
  Widget build(BuildContext context) {
    debugPrint('Shell rebuilt');
    return MaterialApp(
      title: 'Paper & Pine',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE87932)),
      ),
      home: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            BooksScreen(cart: _cart, onAdd: _add),
            CartScreen(cart: _cart, onRemove: _remove),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Books'),
            NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
          ],
        ),
      ),
    );
  }
}

@immutable
class Book {
  const Book(this.title, this.author, this.price, this.color);
  final String title;
  final String author;
  final double price;
  final Color color;
}

const catalog = [
  Book('The Creative Act', 'Rick Rubin', 18.50, Color(0xFFE8D7BE)),
  Book('Atomic Habits', 'James Clear', 16.00, Color(0xFFD8E6D6)),
  Book('The Midnight Library', 'Matt Haig', 14.25, Color(0xFFD7DDF0)),
  Book('Ikigai', 'Héctor García', 12.75, Color(0xFFF1D8CD)),
];

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart, required this.onRemove});
  final List<Book> cart;
  final ValueChanged<Book> onRemove;

  @override
  Widget build(BuildContext context) {
    debugPrint('CartScreen rebuilt');
    final total = cart.fold<double>(0, (sum, book) => sum + book.price);
    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body: cart.isEmpty
          ? const Center(child: Text('Your next favorite is waiting.'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final book in cart)
                  ListTile(
                    leading: CircleAvatar(
                        backgroundColor: book.color,
                        child: const Icon(Icons.menu_book)),
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('\$${book.price.toStringAsFixed(2)}'),
                      IconButton(
                          onPressed: () => onRemove(book),
                          icon: const Icon(Icons.close)),
                    ]),
                  ),
                const Divider(height: 32),
                Text('Total  \$${total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
    );
  }
}
