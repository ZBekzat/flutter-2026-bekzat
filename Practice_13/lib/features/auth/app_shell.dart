import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_model.dart';
import 'login_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../users/users_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.prefs,
    required this.initialAvatarPath,
  });

  final SharedPreferencesAsync prefs;
  final String? initialAvatarPath;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthModel>().signedIn) return const LoginScreen();
    final pages = [
      const UsersScreen(),
      SettingsScreen(prefs: widget.prefs),
      ProfileScreen(prefs: widget.prefs, initialPath: widget.initialAvatarPath),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
