import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/auth_model.dart';
import '../features/settings/settings_model.dart';
import '../features/users/users_model.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.prefs});

  final SharedPreferencesAsync prefs;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities =
        context
            .watch<UsersModel>()
            .items
            .map((user) => user.city)
            .toSet()
            .toList()
          ..sort();
    final cityValue = cities.contains(settings.city) ? settings.city : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (value) => unawaited(settings.setDark(value)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: DropdownButtonFormField<String>(
              key: ValueKey<String?>(cityValue),
              initialValue: cityValue,
              decoration: const InputDecoration(
                labelText: 'Filter users by city',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('All cities'),
                ),
                ...cities.map(
                  (city) => DropdownMenuItem(value: city, child: Text(city)),
                ),
              ],
              onChanged: (city) => unawaited(settings.setCity(city)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(context.watch<ApiClient>().host),
              onTap: () => _chooseHost(context),
            ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => unawaited(context.read<AuthModel>().logout()),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseHost(BuildContext context) async {
    final api = context.read<ApiClient>();
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Select API host'),
        children: [
          for (final host in [
            'jsonplaceholder.typicode.com',
            'example.invalid',
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, host),
              child: Text(host),
            ),
        ],
      ),
    );
    if (selected == null || !context.mounted) return;
    final users = context.read<UsersModel>();
    api.host = selected;
    await prefs.setString('developerApiHost', selected);
    await users.load();
  }
}
