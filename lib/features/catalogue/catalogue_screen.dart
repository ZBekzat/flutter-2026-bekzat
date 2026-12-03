import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/list_states.dart';
import '../../core/navigation/app_routes.dart';
import 'catalogue_book.dart';
import 'catalogue_notifier.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Discover books')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) =>
                  context.read<CatalogueNotifier>().load(value),
              decoration: InputDecoration(
                hintText: 'Search title or author',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.clear();
                    context.read<CatalogueNotifier>().load('');
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<CatalogueNotifier>().load(),
              child: _body(context, model),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, CatalogueNotifier model) {
    if (model.loading && model.items.isEmpty) return const LoadingState();
    if (model.error != null && model.items.isEmpty) {
      return ErrorState(
        message: model.error!,
        onRetry: () => context.read<CatalogueNotifier>().load(),
      );
    }
    if (model.items.isEmpty) {
      return EmptyState(
        message: 'No books match that search.',
        action: 'Search again',
        onAction: () => context.read<CatalogueNotifier>().load(''),
      );
    }
    return DataState(
      child: Column(
        children: [
          if (model.stale)
            MaterialBanner(
              content: const Text('Offline: showing saved catalogue results.'),
              actions: [
                TextButton(
                  onPressed: () => context.read<CatalogueNotifier>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final grid = box.maxWidth >= 600;
                return grid
                    ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 270,
                              mainAxisExtent: 100,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                        itemCount: model.items.length,
                        itemBuilder: (context, i) =>
                            _tile(context, model.items[i]),
                      )
                    : ListView.builder(
                        itemCount: model.items.length,
                        itemBuilder: (context, i) =>
                            _tile(context, model.items[i]),
                      );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, CatalogueBook book) => Card(
    child: ListTile(
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('${book.author.name} · ${book.year ?? 'Year unknown'}'),
      leading: const Icon(Icons.menu_book),
      onTap: () =>
          Navigator.pushNamed(context, AppRoutes.detail, arguments: book),
    ),
  );
}
