import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/book.dart';
import 'models/cart.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear your bag?'),
        content: const Text('All books will be removed from your bag.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep books')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Clear cart')),
        ],
      ),
    );
    if (!context.mounted) return;
    if (confirmed == true) context.read<Cart>().clear();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('CartScreen rebuilt');
    final cart = context.watch<Cart>();
    final items = cart.items.entries.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Your bag'), actions: [
        TextButton.icon(
          onPressed: items.isEmpty ? null : () => _confirmClear(context),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Clear'),
        ),
        const SizedBox(width: 8),
      ]),
      body: items.isEmpty
          ? const _EmptyCart()
          : Column(children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final entry = items[index];
                    return _CartItem(book: entry.key, quantity: entry.value);
                  },
                ),
              ),
              const _CartTotal(),
            ]),
    );
  }
}

class _CartItem extends StatelessWidget {
  const _CartItem({required this.book, required this.quantity});
  final Book book;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    debugPrint('CartItem(${book.id}) rebuilt');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(
              width: 54,
              height: 68,
              decoration: BoxDecoration(
                  color: Color(book.coverColor),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.menu_book_rounded)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(book.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(book.author, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 5),
                Text('${book.price.toStringAsFixed(0)} ₸ за шт.'),
              ])),
          Column(children: [
            IconButton.filledTonal(
                tooltip: 'Increase quantity',
                onPressed: () => context.read<Cart>().increment(book),
                icon: const Icon(Icons.add, size: 18),
                visualDensity: VisualDensity.compact),
            Text('$quantity',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            IconButton(
                tooltip: 'Remove book',
                onPressed: () => context.read<Cart>().remove(book),
                icon: const Icon(Icons.delete_outline, size: 18),
                visualDensity: VisualDensity.compact),
          ]),
        ]),
      ),
    );
  }
}

class _CartTotal extends StatefulWidget {
  const _CartTotal();

  @override
  State<_CartTotal> createState() => _CartTotalState();
}

class _CartTotalState extends State<_CartTotal> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) => Consumer<Cart>(
        builder: (context, cart, child) {
          debugPrint('CartTotal rebuilt');
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Row(children: [
                  Expanded(
                      child: Text('Order summary',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700))),
                  Icon(_expanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_up),
                ]),
              ),
              if (_expanded) ...[
                const SizedBox(height: 12),
                Row(children: [
                  const Expanded(child: Text('Items in your bag')),
                  Text('${cart.totalItems} books'),
                ]),
                const SizedBox(height: 14),
                SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                        onPressed: () {},
                        child: const Text('Continue to checkout'))),
              ],
              if (child != null)
                Row(children: [
                  child,
                  const Spacer(),
                  Text('${cart.total.toStringAsFixed(0)} ₸',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800))
                ]),
            ]),
          );
        },
        child: const Text('Total'),
      );
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) => Center(
          child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.menu_book_rounded,
              size: 64, color: Color(0xFFE87932)),
          const SizedBox(height: 12),
          Text('Your bag is waiting',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('Find something lovely to read.'),
        ]),
      ));
}
