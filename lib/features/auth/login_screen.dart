import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_notifier.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final keyForm = GlobalKey<FormState>();
  final username = TextEditingController();
  final password = TextEditingController();
  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: _loginForm(context));

  Widget _loginForm(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: keyForm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _header(context),
                const SizedBox(height: 24),
                _usernameField(),
                _passwordField(),
                if (auth.error != null) _errorMessage(context, auth.error!),
                const SizedBox(height: 16),
                _submitButton(context, auth.loading),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Column(
    children: [
      const Icon(Icons.auto_stories, size: 56),
      Text(
        'Reading Tracker',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    ],
  );

  Widget _usernameField() => TextFormField(
    controller: username,
    decoration: const InputDecoration(labelText: 'Username'),
    validator: (value) =>
        value == null || value.trim().isEmpty ? 'Enter a username' : null,
    textInputAction: TextInputAction.next,
  );

  Widget _passwordField() => TextFormField(
    controller: password,
    decoration: const InputDecoration(labelText: 'Password'),
    obscureText: true,
    validator: (value) => value == null || value.length < 4
        ? 'Use at least four characters'
        : null,
  );

  Widget _errorMessage(BuildContext context, String message) => Padding(
    padding: const EdgeInsets.all(8),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  Widget _submitButton(BuildContext context, bool loading) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: loading
          ? null
          : () async {
              if (keyForm.currentState!.validate()) {
                await context.read<AuthNotifier>().signIn(
                  username.text,
                  password.text,
                );
              }
            },
      child: loading
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(),
            )
          : const Text('Sign in'),
    ),
  );
}
