// ignore_for_file: avoid_print

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_10/api/fake_api.dart';

void main() {
  testWidgets('records the nonblocking Level 1 event order', (tester) async {
    final events = <String>[];

    print('A');
    events.add('A');
    unawaited(Future<void>.delayed(const Duration(seconds: 2), () {
      print('B');
      events.add('B');
    }));
    print('C');
    events.add('C');

    final api = FakeApi();
    unawaited(api.fetchStudents().then((students) {
      print('${students.length} students');
      events.add('${students.length} students');
    }));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('first frame');
      events.add('first frame');
    });

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    expect(events, ['A', 'C', 'first frame']);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(events, ['A', 'C', 'first frame', 'B', '6 students']);
  });
}
