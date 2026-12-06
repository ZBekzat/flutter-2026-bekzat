import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/no_connection_exception.dart';
import '../settings/settings_model.dart';
import 'user.dart';
import 'users_model.dart';
import 'user_detail_screen.dart';
import 'widgets/users_header.dart';
import 'widgets/user_filter_row.dart';
import 'widgets/empty_users_view.dart';
import 'widgets/users_error_view.dart';
import 'widgets/offline_banner.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    final visible = model.items
        .where((user) => city == null || user.city == city)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const UsersHeader()),
      body: Column(
        children: [
          UserFilterRow(
            cities: model.items.map((user) => user.city).toSet().toList()
              ..sort(),
          ),
          if (model.fromCache)
            OfflineBanner(onRetry: () => unawaited(model.load())),
          if (model.error != null)
            Expanded(
              child: UsersErrorView(
                message: _errorMessage(model.error!),
                onRetry: () => unawaited(model.load()),
              ),
            )
          else if (model.loading && model.items.isEmpty)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (visible.isEmpty)
            const Expanded(child: EmptyUsersView())
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: model.load,
                child: ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) =>
                      _tile(context, visible[index]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _errorMessage(Object error) => error is NoConnectionException
      ? 'No connection and no saved user list is available.'
      : error.toString();

  Widget _tile(BuildContext context, User user) => ListTile(
    leading: CircleAvatar(child: Text(user.name.isEmpty ? '?' : user.name[0])),
    title: Text(user.name),
    subtitle: Text('${user.email} · ${user.city}'),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => unawaited(
      Navigator.push<void>(
        context,
        MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: user)),
      ),
    ),
  );
}
