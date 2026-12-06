import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/app_shell.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/demo_user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatarPath = await prefs.getString('avatarPath');
  final savedHost = await prefs.getString('developerApiHost');
  final secureStore = SecureStore();
  final token = await secureStore.readToken();
  final api = ApiClient(
    host: kDebugMode ? savedHost ?? Env.host : Env.host,
    store: secureStore,
  );
  final UserRepository repo = Env.useFakes
      ? DemoUserRepository()
      : HttpUserRepository(api, cache: UsersCache());
  // final UserRepository repo = FakeUserRepository();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark: dark, city: city),
        ),
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(
          create: (_) => AuthModel(secureStore, initialToken: token),
        ),
        ChangeNotifierProvider(create: (_) => UsersModel(repo)..load()),
      ],
      child: UsersApp(prefs: prefs, initialAvatarPath: avatarPath),
    ),
  );
}

class UsersApp extends StatelessWidget {
  const UsersApp({
    super.key,
    required this.prefs,
    required this.initialAvatarPath,
  });
  final SharedPreferencesAsync prefs;
  final String? initialAvatarPath;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return MaterialApp(
      title: 'Users',
      themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: AppShell(prefs: prefs, initialAvatarPath: initialAvatarPath),
    );
  }
}
