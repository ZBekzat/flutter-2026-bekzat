import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_screen.dart';
import 'books_screen.dart';
import 'models/cart.dart';

void main() => runApp(
      ChangeNotifierProvider(
        create: (_) => Cart(),
        child: const Shell(),
      ),
    );

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Paper & Pine',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE87932),
            surface: const Color(0xFFFFFBF7),
          ),
          scaffoldBackgroundColor: const Color(0xFFFFFBF7),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFFFBF7)),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        home: const _BookstoreShell(),
      );
}

class _BookstoreShell extends StatefulWidget {
  const _BookstoreShell();

  @override
  State<_BookstoreShell> createState() => _BookstoreShellState();
}

class _BookstoreShellState extends State<_BookstoreShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    debugPrint('BookstoreShell rebuilt');
    return Scaffold(
      body: _tab == 0 ? const BooksScreen() : const CartScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.menu_book_rounded), label: 'Discover'),
          NavigationDestination(
              icon: Icon(Icons.shopping_bag_outlined), label: 'My bag'),
        ],
      ),
    );
  }
}
