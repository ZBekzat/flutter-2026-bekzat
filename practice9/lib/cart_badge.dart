import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/cart.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<Cart, int>((cart) => cart.count);
    debugPrint('CartBadge rebuilt (select count=$count)');
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.shopping_bag_outlined)),
    );
  }
}
