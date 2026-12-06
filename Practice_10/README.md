# Practice 10: The Data Arrives Later

A standalone Flutter app demonstrating delayed API calls, four loading states, `FutureBuilder`, cancellable streams, and reliable asynchronous save error handling.

## Technologies

- Dart and Flutter
- Material 3 widgets
- `Future`, `async`/`await`, `Stream`, `StreamBuilder`, and `StreamSubscription`
- Flutter widget tests

## Project structure

```text
lib/
  api/fake_api.dart          Student model and delayed fake API
  api/countdown.dart         Async countdown stream
  widgets/                   Loading, error, empty, and student list views
  students_screen.dart       Manual loading states and Save action
  students_future_screen.dart FutureBuilder version and compact switch
  countdown_screen.dart      StreamBuilder and manual subscription versions
  main.dart                  Three-option home navigation
test/
  event_loop_demo_test.dart  Repeatable Level 1 print-order experiment
  practice_10_test.dart      Navigation, states, countdown, and save checks
NOTES.md                     Async experiment observations and limitations
DEFENCE.md                   Bilingual oral defence guide and questions
```

## Install and run

From this directory:

```sh
flutter pub get
flutter run
```

The home screen opens three routes: **By hand**, **FutureBuilder**, and **Countdown**.

## Five levels

1. **A fake API that fails:** `FakeApi.fetchStudents()` waits two seconds and fails on every third request. `save()` waits one second and rejects each second save across route instances.
2. **Four states by hand:** `StudentsScreen` handles error, loading, empty, and data states with nullable state fields and `mounted` checks.
3. **FutureBuilder done right:** a stored Future prevents switch-driven rebuilds from starting new requests. Retry explicitly assigns a new Future.
4. **A countdown that stops:** Version A uses `StreamBuilder`; Version B listens manually and cancels its `StreamSubscription` in `dispose()`.
5. **Errors that do not vanish:** Save is awaited, reports `StateError` in a SnackBar, disables itself while pending, and pops only after success.

## Important code

- `lib/api/fake_api.dart`: `Student`, `NoConnectionException`, `FakeApi.fetchStudents()`, `FakeApi.save()`.
- `lib/students_screen.dart`: `initState()`, `_load()`, four ordered UI states, `_saveStudents()`.
- `lib/students_future_screen.dart`: stored `_future`, `_retry()`, FutureBuilder branches, compact switch.
- `lib/api/countdown.dart`: `countdown(int from)` async generator.
- `lib/countdown_screen.dart`: StreamBuilder, `listen()`, and subscription cancellation.
- `lib/main.dart`: the three navigation buttons.
- `analysis_options.yaml`: enables `unawaited_futures`.

## Screenshots

`screenshot_error.png` and `screenshot_countdown.png` are not included because Computer Use timed out while accessing the running Chrome window. The app ran in Chrome and can be captured manually using the steps in `NOTES.md`; no placeholder images are included.

## Verify behavior

```sh
flutter analyze
flutter test
```

On **By hand**, the first load succeeds; press the reload icon twice to reach the third request and see the deterministic error, then press Retry to load again. The FutureBuilder switch changes tile density without another request; the reload icon starts a new attempt. On Countdown, select either version. In By hand, save once to succeed and return home, reopen the screen, then save again to see the rejection SnackBar.

The app does not include temporary blocking `sleep()` code or an intentionally unhandled save Future; those are experiments described in `NOTES.md` and must not be left in the final app.
