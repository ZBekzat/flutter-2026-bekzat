import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_badge.dart';
import 'catalog.dart';
import 'models/book.dart';
import 'models/cart.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    debugPrint('BooksScreen rebuilt');
    final books = catalog.where((book) {
      final query = _query.trim().toLowerCase();
      return query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PAPER & PINE',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.8)),
              Text('Find your next read',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            ]),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 16), child: CartBadge())
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFFFE9D9), Color(0xFFFFF4E9)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('SLOW DOWN.\nTURN A PAGE.',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                fontWeight: FontWeight.w800, height: 1.12)),
                    const SizedBox(height: 8),
                    const Text('Good stories make good company.'),
                  ])),
              const Icon(Icons.auto_stories_rounded,
                  size: 62, color: Color(0xFFE87932)),
            ]),
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search books or authors',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
                child: Text('Staff picks',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800))),
            Text('${books.length} books',
                style: Theme.of(context).textTheme.bodySmall),
          ]),
          const SizedBox(height: 10),
          if (books.isEmpty)
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child:
                    Center(child: Text('No books found. Try another search.')))
          else
            for (final book in books) _BookCard(book: book),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            _BookCover(book: book, width: 68, height: 92),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(book.category.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE87932))),
                  const SizedBox(height: 3),
                  Text(book.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Text(book.author,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.black54)),
                  const SizedBox(height: 8),
                  Text('\$${book.price.toStringAsFixed(2)}',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ])),
            IconButton.filledTonal(
              tooltip: 'Add ${book.title}',
              onPressed: () {
                if (context.read<Cart>().add(book)) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(const SnackBar(
                        content: Text('Added'),
                        duration: Duration(seconds: 1)));
                }
              },
              icon: const Icon(Icons.add_rounded),
            ),
          ]),
        ),
      );
}

class _BookCover extends StatelessWidget {
  const _BookCover(
      {required this.book, required this.width, required this.height});
  final Book book;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
            color: Color(book.coverColor),
            borderRadius: BorderRadius.circular(12)),
        child: Icon(Icons.menu_book_rounded,
            size: 34, color: Theme.of(context).colorScheme.primary),
      );
}
