import 'dart:async';

import 'package:flutter/material.dart';

import 'api/countdown.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  late final Stream<int> _stream = countdown(10);
  int _version = 0;
  int _left = 10;
  late StreamSubscription<int> _sub;

  @override
  void initState() {
    super.initState();
    _sub = countdown(10).listen((value) {
      if (mounted) setState(() => _left = value);
    });
  }

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Countdown')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Version A')),
                  ButtonSegment(value: 1, label: Text('Version B')),
                ],
                selected: {_version},
                onSelectionChanged: (selection) =>
                    setState(() => _version = selection.first),
              ),
            ),
            Expanded(
              child: Center(
                child: _version == 0
                    ? StreamBuilder<int>(
                        stream: _stream,
                        builder: (context, snapshot) => Text(
                          '${snapshot.data ?? 10}',
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                      )
                    : Text(
                        '$_left',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
              ),
            ),
          ],
        ),
      );
}
