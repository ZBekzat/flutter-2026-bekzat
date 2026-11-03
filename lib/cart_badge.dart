import 'package:flutter/material.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    debugPrint('CartBadge rebuilt');
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Padding(
          padding: EdgeInsets.all(10), child: Icon(Icons.shopping_bag_outlined)),
    );
  }
}
