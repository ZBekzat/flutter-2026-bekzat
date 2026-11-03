import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_09/cart_badge.dart';
import 'package:practice_09/catalog.dart';
import 'package:practice_09/main.dart';
import 'package:practice_09/models/cart.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('select badge reacts to distinct count, not quantity',
      (tester) async {
    final cart = Cart();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: MaterialApp(
          home: Scaffold(
            appBar: AppBar(actions: [const CartBadge()]),
          ),
        ),
      ),
    );

    cart.add(catalog.first);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    cart.increment(catalog.first);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    cart.dispose();
  });

  testWidgets(
      'adds distinct books, increments, removes, confirms clear and searches',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => Cart(),
        child: const Shell(),
      ),
    );
    await tester.pumpAndSettle();

    final creativeAct = find.byTooltip('Add The Creative Act');
    await tester.ensureVisible(creativeAct);
    await tester.tap(creativeAct);
    await tester.pump();
    expect(find.text('Added'), findsOneWidget);

    await tester.tap(creativeAct);
    await tester.pump();
    expect(find.text('1'),
        findsOneWidget); // A repeated add stays one distinct book.

    final atomicHabits = find.byTooltip('Add Atomic Habits');
    await tester.ensureVisible(atomicHabits);
    await tester.tap(atomicHabits);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('My bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase quantity').first);
    await tester.pumpAndSettle();
    expect(find.text('\$53.00'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove book').last);
    await tester.pumpAndSettle();
    expect(find.text('Atomic Habits'), findsNothing);
    expect(find.text('\$37.00'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Clear your bag?'), findsOneWidget);
    await tester.tap(find.text('Keep books'));
    await tester.pumpAndSettle();
    expect(find.text('The Creative Act'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Clear your bag?'), findsOneWidget);
    await tester.tap(find.text('Clear cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your bag is waiting'), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ikigai');
    await tester.pumpAndSettle();
    expect(find.text('Ikigai'), findsOneWidget);
    expect(find.text('Atomic Habits'), findsNothing);
  });
}
