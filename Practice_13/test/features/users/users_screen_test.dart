import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:users_app/features/settings/settings_model.dart';
import 'package:users_app/features/users/users_model.dart';
import 'package:users_app/features/users/users_screen.dart';
import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    final repository = FakeUserRepository(fail: true);
    final model = UsersModel(repository);
    await model.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider(
            create: (_) => SettingsModel(
              SharedPreferencesAsync(),
              dark: false,
              city: null,
            ),
          ),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );
    expect(find.textContaining('No connection'), findsOneWidget);
    repository.delay = const Duration(seconds: 1);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
  });
}
