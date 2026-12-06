import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/settings/settings_model.dart';
import '../features/users/users_model.dart';
import 'user_detail_screen.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final users = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    final errorMessage = users.error;
    final visible = users.items
        .where((user) => city == null || user.city == city)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: Column(
        children: [
          if (users.fromCache)
            MaterialBanner(
              content: const Text('Saved data · no connection · Retry'),
              actions: [
                TextButton(
                  onPressed: () => unawaited(users.load()),
                  child: const Text('Retry'),
                ),
              ],
            ),
          if (errorMessage != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(errorMessage, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => unawaited(users.load()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (users.loading && users.items.isEmpty)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (visible.isEmpty)
            const Expanded(child: Center(child: Text('No users in this city.')))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: users.load,
                child: ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final user = visible[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(user.name.isEmpty ? '?' : user.name[0]),
                      ),
                      title: Text(user.name),
                      subtitle: Text('${user.email} · ${user.city}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => unawaited(
                        Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => UserDetailScreen(user: user),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
