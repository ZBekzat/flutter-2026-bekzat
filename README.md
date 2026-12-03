# Reading Tracker

A Flutter app for finding books in Open Library and tracking a personal reading shelf. The project is prepared for Mobile Development Lab 2; backend provisioning, team identity confirmation, genuine screenshots, signed release, and physical-device checks remain outstanding.

## Screenshots

No genuine application screenshots have been captured yet. Capture the catalogue and collection screens from a running app and save them as `docs/screenshots/catalogue.png` and `docs/screenshots/collection.png` before submission.

## Install and run

Install a Flutter SDK with Dart 3.13.2 or newer and Android tooling, then run:

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

Fake mode needs no network and provides deterministic catalogue and collection data. For hosted APIs, configure `COLLECTION_HOST` to the MockAPI project host and run with the production environment JSON after provisioning the service:

```sh
flutter run --dart-define-from-file=env/local.json
```

`env/local.json` and `env/prod.json` currently contain a clearly marked MockAPI host placeholder. Real catalogue search uses Open Library at `https://openlibrary.org/search.json`; the collection endpoint is `https://<project-id>.mockapi.io/books`. Demo sign-in in non-fake mode uses DummyJSON `https://dummyjson.com/auth/login`. Do not enter personal credentials into the demo service.

## Architecture in five lines

1. `core/api` builds HTTPS requests, applies auth headers and maps HTTP failures.
2. Feature repositories own serialization and HTTP/fake data sources.
3. `ChangeNotifier` classes expose data, loading and errors to the UI.
4. Screens render reusable list states and call notifiers from user actions.
5. `main.dart` loads saved preferences and the secure token before app startup.

## Features

- Catalogue: API query search, pull-to-refresh, responsive grid at 600 px, detail and Open Library link.
- Personal shelf: collection CRUD, status, page counts, rating/review fields and date added.
- Authentication: secure token storage and fake sign-in; real demo sign-in uses DummyJSON.
- Offline: catalogue responses are cached in the application documents directory and used only after a connection failure.
- Settings: dark mode, default filter and profile photo path persist across restarts. Camera/gallery access requests permissions on action.
- About: version, build mode, environment, API hosts and licence page.

## Tests and checks

Tests are under `test/` and use deterministic fakes or `MockClient`; they do not make live API calls. Run `flutter test`. The executed suite passed 23 tests, including model round-tripping and invalid fields, fake CRUD, auth/catalogue/collection notifier states, both list retry widgets, API status mapping, socket and timeout errors, decoding, endpoint status expectations, and headers.

Run the layer boundary check with `sh tool/check_layers.sh`. Format and analyze using `dart format .` and `flutter analyze`.

## Team and contributions

| Feature area | Owner | Reviewer |
|---|---|---|
| Catalogue and core API | Bekzat (provisional) | Partner name required |
| Collection, auth and storage | Partner name required (provisional) | Bekzat |
| Settings, profile, About, tests, release | Assign named owners in `TEAM.md` |

Partner identity and decision owners are not invented. `TEAM.md` contains the API URLs, ownership placeholders, contribution rules, and decisions that the pair must confirm. Add contribution evidence from `git shortlog -sn` after the team commits exist.

## Release preparation

Version is `1.0.1+2` in `pubspec.yaml`. The Android application ID is `kz.bekzat.readingtracker`. Release signing still uses the Android debug key; no upload keystore is created or claimed. Once the MockAPI host and upload key are configured, create a versioned archive with:

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Archive the arm64 APK and matching symbols under `releases/1.0.1+2/`. Inspect the certificate with `apksigner verify --print-certs <apk>`. Follow `docs/release.md` for the signing steps. GitHub Releases `v1.0.0` and `v1.0.1` are not published. Do not represent them as published until the APK is attached.

## Fourteen-point pre-release checklist

- [ ] Team members, owners, and reviewers confirmed in `TEAM.md`.
- [ ] Every feature folder has a named owner and reviewer.
- [ ] MockAPI project created and actual host configured.
- [ ] Postman request/response evidence saved under `docs/`.
- [ ] Two genuine app screenshots saved under `docs/screenshots/`.
- [x] `flutter pub get` completes successfully: output reported “Got dependencies!”.
- [x] `dart format lib/core lib/features lib/main.dart test` completes successfully: 27 files checked, zero changes on the final run.
- [x] `flutter analyze` reports zero issues: final Flutter analyzer output says “No issues found!”.
- [x] `flutter test` passes offline: 15 tests passed in about one second.
- [x] Layer check passes: `bash tool/check_layers.sh` printed no violations.
- [ ] Production upload keystore created locally and excluded from Git.
- [ ] Release APK uses upload certificate; certificate fingerprint recorded.
- [ ] Symbols and arm64 APK archived under version-specific release folder.
- [ ] Real-phone mobile-data, offline, permission and navigation checks completed.

All boxes remain unchecked because this environment has not produced proof for those release gates. In particular, no screenshot, physical-device run, signed release APK, or GitHub release exists yet.

## GitHub Releases and submission

Create release notes from `CHANGELOG.md` only after matching builds exist. Submission commands after reviewing the changes:

```powershell
git switch -c feature/reading-tracker-lab2
git add lib test docs env TEAM.md CHANGELOG.md README.md pubspec.yaml pubspec.lock android ios tool
git diff --cached --check
git diff --cached --stat
git commit -m "Build reading tracker REST API client"
git push -u origin feature/reading-tracker-lab2
```

Open a PR and request partner review; these commands do not publish a release. Existing untracked practice folders are not included in the staging command.

## Decisions

The app uses Open Library because its search endpoint exposes book subjects and author data useful for a nested catalogue model; owner pending. The personal shelf is a separate resource because catalogue entries are public while reading progress belongs to the user; owner pending. `ApiClient` centralizes request headers so screens and repositories do not handle tokens; owner pending. Repositories isolate the API format from notifier and widget code; owner pending. Deterministic fakes allow the defence build to run offline; owner pending. The cache is used only after a connection exception so server failures remain visible; owner pending. Shared preferences store display choices because they are not secrets; owner pending. Secure storage stores the bearer token because it is authentication material; owner pending. The profile photo path is persisted as a setting and points to a user-selected file; owner pending. A responsive grid is used for wider catalogue layouts so book cards use available width; owner pending.

## Defence and code map

See [docs/DEFENCE_GUIDE.md](docs/DEFENCE_GUIDE.md) for bilingual questions and quick source navigation. Line numbers should be recalculated after the final edit with `rg -n 'class ApiClient|Future<void> load|Future<void> _save|Future<void> main' lib`.
