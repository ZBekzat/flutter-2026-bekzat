import 'package:flutter/material.dart';

import 'cart_badge.dart';
import 'main.dart' show Book, catalog;

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key, required this.cart, required this.onAdd});
  final List<Book> cart;
  final ValueChanged<Book> onAdd;

  @override
  Widget build(BuildContext context) {
    debugPrint('BooksScreen rebuilt');
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('PAPER & PINE', style: TextStyle(fontSize: 12, letterSpacing: 1.5)),
          Text('Find your next read'),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CartBadge(count: cart.length),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('A little inspiration for your shelf.',
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 18),
          for (final book in catalog)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Container(
                      width: 68,
                      height: 88,
                      decoration: BoxDecoration(
                          color: book.color,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.menu_book, size: 34)),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(book.title,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(book.author,
                            style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 10),
                        Text('\$${book.price.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleSmall),
                      ])),
                  IconButton.filledTonal(
                      onPressed: () => onAdd(book),
                      icon: const Icon(Icons.add_shopping_cart)),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
