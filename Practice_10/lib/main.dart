import 'dart:async';

import 'package:flutter/material.dart';

import 'countdown_screen.dart';
import 'students_future_screen.dart';
import 'students_screen.dart';

void main() {
  runApp(const PracticeTenApp());
}

class PracticeTenApp extends StatelessWidget {
  const PracticeTenApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'The Data Arrives Later',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const HomeScreen(),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('The Data Arrives Later')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NavigationButton(
                label: 'By hand',
                onPressed: () => unawaited(Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const StudentsScreen(),
                  ),
                )),
              ),
              _NavigationButton(
                label: 'FutureBuilder',
                onPressed: () => unawaited(Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const StudentsFutureScreen(),
                  ),
                )),
              ),
              _NavigationButton(
                label: 'Countdown',
                onPressed: () => unawaited(Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CountdownScreen(),
                  ),
                )),
              ),
            ],
          ),
        ),
      );
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: 220,
          child: FilledButton(onPressed: onPressed, child: Text(label)),
        ),
      );
}
