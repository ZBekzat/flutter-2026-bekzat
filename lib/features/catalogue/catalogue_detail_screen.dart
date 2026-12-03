import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../collection/collection_notifier.dart';
import '../collection/reading_item.dart';
import 'catalogue_book.dart';

class CatalogueDetailScreen extends StatelessWidget {
  const CatalogueDetailScreen({super.key, required this.book});
  final CatalogueBook book;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Book details')),
    body: _details(context),
  );

  Widget _details(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      if (book.coverUrl.isNotEmpty) _cover(),
      Text(book.title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text('By ${book.author.name}'),
      Text('First published: ${book.year ?? 'Unknown'}'),
      const SizedBox(height: 16),
      Text(
        'Subjects: ${book.subjects.isEmpty ? 'Not listed' : book.subjects.join(', ')}',
      ),
      const SizedBox(height: 24),
      _addButton(context),
      if (book.key.isNotEmpty) _openButton(context),
    ],
  );

  Widget _cover() => Center(
    child: Image.network(
      book.coverUrl,
      height: 240,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.menu_book, size: 120),
    ),
  );

  Widget _addButton(BuildContext context) => FilledButton.icon(
    onPressed: () async {
      final saved = await context.read<CollectionNotifier>().save(
        ReadingItem(
          title: book.title,
          author: book.author.name,
          description: book.subjects.join(', '),
          dateAdded: DateTime.now(),
        ),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved == null ? 'Could not save book.' : 'Added to your shelf.',
          ),
        ),
      );
    },
    icon: const Icon(Icons.bookmark_add),
    label: const Text('Add to my shelf'),
  );

  Widget _openButton(BuildContext context) => TextButton(
    onPressed: () async {
      final uri = Uri.https('openlibrary.org', book.key);
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the catalogue link.')),
        );
      }
    },
    child: const Text('Open in Open Library'),
  );
}
