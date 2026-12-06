# Practice 10 observations

## Level 1 event order

The assignment predicts `A`, `C`, the first frame, then `B` and `6 students` after approximately two seconds. The first two lines follow directly from synchronous execution; both delayed callbacks are scheduled and do not pause `main()`.

**Actual run:** The isolated widget-test reproduction in `test/event_loop_demo_test.dart` produced this captured order:

```text
A
C
fetchStudents #0
first frame
B
6 students
```

The test registered the `B` timer before starting the API request, then rendered a frame before advancing the test clock by two seconds. In that run, `B` appeared before the API completion. This is the test's actual output, including FakeApi's request log; `main.dart` is restored without the temporary experiment.

A separate temporary three-request run logged `fetchStudents #0`, `#1`, and `#2`; the third unawaited Future produced the captured test-runner exception `Instance of 'NoConnectionException'`. The test intentionally failed because no code handled that Future, then the experiment file was removed.

`Future.delayed` creates a Future that completes later. It returns control to the event loop, allowing synchronous code, frame scheduling, and other events to run while the timer is pending. In a temporary widget-test experiment, `sleep(const Duration(seconds: 2))` took about two seconds while a queued timer remained `false`; after the test event loop resumed, the timer became `true`. This confirms that `sleep()` from `dart:io` blocks the isolate synchronously, so no Dart event or frame can run until sleep returns.

The final app removes the temporary blocking experiment and contains no `sleep()` call. `test/event_loop_demo_test.dart` is a repeatable, isolated reproduction of the nonblocking callback order. The blocking comparison was run as a temporary test, which was then removed. The final API uses `await Future.delayed`.

## Level 2 disposal experiment

The intentionally unguarded temporary run printed this exact first line:

```text
setState() called after dispose(): _StudentsScreenState#80cfa(lifecycle state: defunct, not mounted)
```

The object hash is generated at runtime and may differ on another run. The final `_load()` restores both success and catch guards with `if (!mounted) return;`. The widget tests exercise loading, data, and deterministic error/Retry. A temporary `FakeApi(empty: true)` run showed `No students yet` and passed; the API configuration was restored afterward.

## Level 3 stored Future

`StudentsFutureScreen` stores its request Future in state. The FutureBuilder switch only rebuilds the widget with the same Future. Creating a Future inside `build()` would start another request whenever any state change rebuilds the screen, causing repeated loading and potentially repeated failures.

## Level 4 cancellation experiment

The final manual subscription calls `cancel()` from `dispose()`, and StreamBuilder owns its own subscription for Version A. Widget tests verified that both subscriptions stop emitting after leaving at `7`; neither test reported an exception. With the manual cancellation and the mounted check temporarily removed, the test captured `setState() called after dispose(): _CountdownScreenState#01218(lifecycle state: defunct, not mounted)`. A later `tick 3` appeared after the test's log capture ended. The test runner interrupted the pump sequence on the callback error, so it did not capture the whole remaining `6` to `0` sequence described in the handout. The final code restores both the mounted guard and `cancel()`.

## Level 5 incorrect Save experiment

The intentionally incorrect Save handler was run twice across route openings. The first call popped the route immediately; the second call also popped before its Future failed. Flutter's test runner captured the unhandled exception as:

```text
Bad state: server rejected 6
```

The analyzer also reported `Missing an 'await' for the 'Future' computed by this expression` on the `_api.save(n)` line. The `Unhandled Exception:` prefix in the assignment is a VM console format and was not emitted by the test harness, so I record the exact captured error text here. The final app awaits save, catches `StateError`, and shows the error in a SnackBar. Save call counts are shared across route instances so the alternating rejection can be reached after a successful route has popped.

The deliberately incorrect handler and test were removed after this experiment; the final implementation is the awaited handler.

## Screenshots

Flutter found Chrome and launched the app there, but Computer Use could not obtain the app window because its approval request timed out. No screenshots were fabricated. To capture them manually:

1. Run `flutter run -d chrome` from `Practice_10`.
2. Open **By hand** and press the reload icon twice; the third API request fails. Use Windows Snipping Tool to save the error view as `Practice_10/screenshot_error.png`.
3. Return home, open **Countdown**, select **Version B**, and capture while the number is changing. Save it as `Practice_10/screenshot_countdown.png`.

Do not create mock or reconstructed screenshots.
