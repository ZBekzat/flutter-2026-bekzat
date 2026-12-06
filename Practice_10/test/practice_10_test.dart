import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_10/main.dart';
import 'package:practice_10/countdown_screen.dart';
import 'package:practice_10/students_future_screen.dart';
import 'package:practice_10/students_screen.dart';

void main() {
  testWidgets('home exposes exactly the three practice destinations',
      (tester) async {
    await tester.pumpWidget(const PracticeTenApp());

    expect(find.text('By hand'), findsOneWidget);
    expect(find.text('FutureBuilder'), findsOneWidget);
    expect(find.text('Countdown'), findsOneWidget);

    await tester.tap(find.text('By hand'));
    await tester.pumpAndSettle();
    expect(find.text('Students · By hand'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('FutureBuilder'));
    await tester.pumpAndSettle();
    expect(find.text('Students · FutureBuilder'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Countdown'));
    await tester.pumpAndSettle();
    expect(find.text('Version A'), findsOneWidget);
    expect(find.text('Version B'), findsOneWidget);
    for (var second = 0; second < 11; second++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }
    expect(find.text('0'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('FutureBuilder switch reuses its one stored request',
      (tester) async {
    final originalDebugPrint = debugPrint;
    final messages = <String>[];
    debugPrint = (message, {wrapWidth}) {
      if (message != null) messages.add(message);
    };
    try {
      await tester.pumpWidget(const MaterialApp(home: StudentsFutureScreen()));
      await tester.pump();
      final toggle = find.byType(Switch);
      for (var i = 0; i < 10; i++) {
        await tester.tap(toggle);
        await tester.pump();
      }
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(messages.where((message) => message.startsWith('fetchStudents')),
          ['fetchStudents #0']);
      expect(find.text('Aida Nurlanova'), findsOneWidget);
    } finally {
      debugPrint = originalDebugPrint;
    }
  });

  testWidgets('by-hand screen loads the student list', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StudentsScreen()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(find.text('Aida Nurlanova'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('leaving during student loading does not call setState',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StudentsScreen()));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('StreamBuilder cancels its countdown when removed',
      (tester) async {
    final originalDebugPrint = debugPrint;
    final ticks = <String>[];
    debugPrint = (message, {wrapWidth}) {
      if (message?.startsWith('tick ') ?? false) ticks.add(message!);
    };
    try {
      await tester.pumpWidget(const MaterialApp(home: CountdownScreen()));
      for (var second = 0; second < 4; second++) {
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
      }
      expect(find.text('7'), findsOneWidget);
      final ticksBeforeLeave = ticks.length;

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(ticks, hasLength(ticksBeforeLeave));
      expect(tester.takeException(), isNull);
    } finally {
      debugPrint = originalDebugPrint;
    }
  });

  testWidgets('manual countdown subscription stops when its screen is removed',
      (tester) async {
    final originalDebugPrint = debugPrint;
    final ticks = <String>[];
    debugPrint = (message, {wrapWidth}) {
      if (message?.startsWith('tick ') ?? false) ticks.add(message!);
    };
    try {
      await tester.pumpWidget(const MaterialApp(home: CountdownScreen()));
      await tester.tap(find.text('Version B'));
      await tester.pump();
      for (var second = 0; second < 4; second++) {
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
      }
      expect(find.text('7'), findsOneWidget);
      final ticksBeforeLeave = ticks.length;

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(ticks, hasLength(ticksBeforeLeave));
      expect(tester.takeException(), isNull);
    } finally {
      debugPrint = originalDebugPrint;
    }
  });

  testWidgets('by-hand error and Retry states are reachable', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StudentsScreen()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    for (var request = 0; request < 2; request++) {
      await tester.tap(find.byTooltip('Reload students'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
    }

    expect(find.text('Could not load students'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Aida Nurlanova'), findsOneWidget);
  });

  testWidgets('FutureBuilder error branch offers a working Retry',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StudentsFutureScreen()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    for (var request = 0; request < 2; request++) {
      await tester.tap(find.byTooltip('Reload students'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
    }

    expect(find.text('Could not load students'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Aida Nurlanova'), findsOneWidget);
  });

  testWidgets('successful and rejected saves are handled visibly',
      (tester) async {
    await tester.pumpWidget(const PracticeTenApp());
    await tester.tap(find.text('By hand'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('The Data Arrives Later'), findsOneWidget);

    await tester.tap(find.text('By hand'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Students · By hand'), findsOneWidget);
    expect(find.text('server rejected 6'), findsOneWidget);
  });
}
