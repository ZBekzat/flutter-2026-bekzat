import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_notifier.dart';
import 'features/auth/auth_repository.dart';
import 'features/catalogue/catalogue_repository.dart';
import 'features/catalogue/catalogue_notifier.dart';
import 'features/collection/collection_repository.dart';
import 'features/collection/collection_notifier.dart';
import 'features/settings/settings_notifier.dart';
import 'features/profile/profile_notifier.dart';
import 'features/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final filter = await prefs.getString('defaultFilter') ?? 'All';
  final photo = await prefs.getString('profilePhoto');
  final store = SecureStore();
  final token = await store.readToken();
  final api = ApiClient(
    createHttpClient(),
    host: Env.apiHost,
    secureStore: store,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsNotifier(prefs, dark: dark, filter: filter),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileNotifier(prefs, photoPath: photo),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(
            store,
            Env.useFakes ? FakeAuthRepository() : HttpAuthRepository(api),
            token: token,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(
            Env.useFakes
                ? FakeCatalogueRepository()
                : HttpCatalogueRepository(api),
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => CollectionNotifier(
            Env.useFakes
                ? FakeCollectionRepository()
                : HttpCollectionRepository(api, Env.collectionHost),
          )..load(),
        ),
        Provider.value(value: api),
      ],
      child: const ReadingTrackerApp(),
    ),
  );
}
