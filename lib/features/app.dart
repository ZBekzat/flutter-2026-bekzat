import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/navigation/app_routes.dart';

import 'auth/auth_notifier.dart';
import 'auth/login_screen.dart';
import 'catalogue/catalogue_screen.dart';
import 'catalogue/catalogue_detail_screen.dart';
import 'collection/collection_screen.dart';
import 'collection/item_form_screen.dart';
import 'settings/settings_notifier.dart';
import 'settings/settings_screen.dart';
import 'about/about_screen.dart';

class ReadingTrackerApp extends StatelessWidget {
  const ReadingTrackerApp({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return MaterialApp(
      title: 'Reading Tracker',
      themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xff176b5b),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xff63c9ae),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      onGenerateRoute: (route) => switch (route.name) {
        AppRoutes.detail => MaterialPageRoute(
          builder: (_) =>
              CatalogueDetailScreen(book: route.arguments as dynamic),
        ),
        AppRoutes.form => MaterialPageRoute(
          builder: (_) => ItemFormScreen(item: route.arguments as dynamic),
        ),
        _ => null,
      },
      home: Consumer<AuthNotifier>(
        builder: (context, auth, _) =>
            auth.signedIn ? const TrackerHome() : const LoginScreen(),
      ),
    );
  }
}

class TrackerHome extends StatefulWidget {
  const TrackerHome({super.key});
  @override
  State<TrackerHome> createState() => _TrackerHomeState();
}

class _TrackerHomeState extends State<TrackerHome> {
  int index = 0;
  static const pages = [
    CatalogueScreen(),
    CollectionScreen(),
    SettingsScreen(),
    AboutScreen(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: index, children: pages),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) => setState(() => index = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.search), label: 'Catalogue'),
        NavigationDestination(icon: Icon(Icons.bookmark), label: 'My shelf'),
        NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        NavigationDestination(icon: Icon(Icons.info_outline), label: 'About'),
      ],
    ),
  );
}
