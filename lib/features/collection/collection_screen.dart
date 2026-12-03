import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/list_states.dart';
import '../../core/navigation/app_routes.dart';
import 'collection_notifier.dart';
import '../settings/settings_notifier.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CollectionNotifier>();
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('My shelf'),
            const SizedBox(width: 8),
            CollectionCountBadge(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await Navigator.pushNamed(context, AppRoutes.form);
          if (saved != null && context.mounted) {
            await context.read<CollectionNotifier>().load();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add book'),
      ),
      body: _body(context, model),
    );
  }

  Widget _body(BuildContext context, CollectionNotifier model) {
    if (model.loading && model.items.isEmpty) return const LoadingState();
    if (model.error != null && model.items.isEmpty) {
      return ErrorState(
        message: model.error!,
        onRetry: () => context.read<CollectionNotifier>().load(),
      );
    }
    if (model.items.isEmpty) {
      return EmptyState(
        message: 'Your shelf is empty. Add a book to start tracking.',
        action: 'Add a book',
        onAction: () async {
          await Navigator.pushNamed(context, AppRoutes.form);
          if (context.mounted) await context.read<CollectionNotifier>().load();
        },
      );
    }
    final filter = context.watch<SettingsNotifier>().filter;
    final visibleItems = filter == 'All'
        ? model.items
        : model.items
              .where((item) => item.status == filter)
              .toList(growable: false);
    if (visibleItems.isEmpty) {
      return Column(
        children: [
          _FilterChoices(value: filter),
          Expanded(
            child: EmptyState(
              message: 'No books match this filter.',
              action: 'Show all',
              onAction: () => context.read<SettingsNotifier>().setFilter('All'),
            ),
          ),
        ],
      );
    }
    return DataState(
      child: Column(
        children: [
          _FilterChoices(value: filter),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<CollectionNotifier>().load(),
              child: ListView.builder(
                itemCount: visibleItems.length,
                itemBuilder: (context, index) {
                  final item = visibleItems[index];
                  return Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Delete this book?'),
                        content: Text(item.title),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ),
                    onDismissed: (_) => context
                        .read<CollectionNotifier>()
                        .remove(item.id ?? ''),
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.all(20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(
                        '${item.author} · ${item.status} · ${(item.progress * 100).round()}%',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final saved = await Navigator.pushNamed(
                            context,
                            AppRoutes.form,
                            arguments: item,
                          );
                          if (saved != null && context.mounted) {
                            await context.read<CollectionNotifier>().load();
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CollectionCountBadge extends StatelessWidget {
  const CollectionCountBadge({super.key});
  @override
  Widget build(BuildContext context) {
    final count = context.select<CollectionNotifier, int>(
      (state) => state.items.length,
    );
    return CircleAvatar(
      radius: 13,
      child: Text('$count', style: const TextStyle(fontSize: 12)),
    );
  }
}

class _FilterChoices extends StatelessWidget {
  const _FilterChoices({required this.value});
  final String value;
  @override
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: ['All', 'Reading', 'Want to read', 'Finished']
          .map(
            (label) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(label),
                selected: value == label,
                onSelected: (_) =>
                    context.read<SettingsNotifier>().setFilter(label),
              ),
            ),
          )
          .toList(),
    ),
  );
}
