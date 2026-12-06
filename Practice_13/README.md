# Practice 13 — Where Things Go

A Users directory app reorganized around feature-first architecture, repository interfaces, deterministic fakes, and testable widgets.

## Architecture

Screens and state live with their features. Shared infrastructure lives in `core/`. Dependencies flow from UI to models to repository contracts, with HTTP and storage adapters underneath.

```text
lib/
  main.dart
  core/api/             API client and exceptions
  core/storage/         secure storage
  features/auth/        sign-in and application shell
  features/settings/    settings and about screens
  features/profile/     profile screen
  features/users/       model, model data, repository and screens
    widgets/            extracted users UI widgets
test/
  features/users/       model, parsing, repository and widget tests
  fakes/                offline repository fake
tool/check_layers.sh    dependency direction check
```

`UserRepository` separates the users feature from its data source. `HttpUserRepository` uses the API client and optional disk cache; `FakeUserRepository` returns two Dart-defined users and supports configurable failure and delay.

`main.dart` is the composition root. It constructs the real `ApiClient`, one `HttpUserRepository`, and injects dependencies into `UsersModel`, `AuthModel`, and `SettingsModel` through providers. For offline demonstration, run `flutter run --dart-define=USE_FAKES=true`; this selects `DemoUserRepository` with two local users. The configurable fake in `test/fakes/` is used by tests.

## Widget extraction

The users header, city filter, empty state, error view, and offline banner are independent widgets. That makes them const-capable where applicable, gives them separate rebuild scopes and DevTools entries, and allows independent tests.

## Parsing and error handling

`Geo.fromJson` enforces the server contract that latitude and longitude arrive as strings and exposes parsed doubles. A regression test demonstrates the `TypeError` for numeric latitude. `HttpUserRepository` catches that invalid server response and maps it to a `BadResponseException` so the app can render its generic error state.

The implementation includes the regression and boundary tests. A real device-runner stack trace was not available in this environment; see `NOTES.md` for the limitation and call path. No device trace is claimed.

## Run

From this directory:

```bash
flutter pub get
flutter run
flutter test
flutter analyze
bash tool/check_layers.sh
```

## Quality check results

Ten tests are authored: three parsing tests, two model tests, four repository tests, and one widget test. These are the actual check results observed during implementation. The test runner stalled before producing output, including when run against one test file; no green test count is claimed.

```text
flutter analyze: No issues found! (ran in 2.1s)
dart format .: Formatted 37 files (0 changed) in 0.12 seconds on the final pass.
flutter test: did not complete; the Flutter test process stalled before output, including a single-file run.
tool/check_layers.sh: exit code 0; no output (executed with Git Bash).
```

`flutter build windows --debug --no-pub` also stalled before output, so a built application artifact was not verified.
