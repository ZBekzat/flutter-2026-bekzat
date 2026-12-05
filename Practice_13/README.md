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

`main.dart` is the composition root. It constructs the real `ApiClient`, one `HttpUserRepository`, and injects dependencies into `UsersModel`, `AuthModel`, and `SettingsModel` through providers. For offline demonstration, select the commented fake repository line in `main.dart`.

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

These are the actual results observed during implementation. Formatting and the complete test suite could not be confirmed because the Dart process stalled before producing output. The initial analyzer run reported only stale test imports, which were corrected afterward; the final analyzer run did not complete.

```text
flutter analyze (initial): 6 issues (1 undefined fake test import; 5 relative test imports). Imports subsequently corrected. Final run: stalled/no output.
dart format .: stalled/no output.
flutter test: not confirmed; combined command stalled/no output.
tool/check_layers.sh: not yet executed in Bash on this Windows host.
```
