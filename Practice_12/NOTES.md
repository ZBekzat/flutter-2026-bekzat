## Verification record

- `flutter pub get`: dependency resolution is present in the updated `pubspec.lock` and `.dart_tool/package_config.json` (`users_app`, `package_info_plus`, icon and splash generators).
- `flutter analyze`: passed with `No issues found!` after final code changes.
- `dart format .`: attempted from the app directory but the process produced no output and remained running beyond 60 seconds; it was stopped. The requested formatting result is therefore unverified.
- `flutter test --no-pub`: one fake-repository unit test is in `test/fake_user_repository_test.dart`, but the command also remained running without output beyond 30 seconds and was stopped. No test pass is claimed.
- `flutter build apk --debug --no-pub`: attempted, remained running without output for more than 60 seconds, then stopped. A 162,837,189-byte debug APK already present in `build/` is timestamped 25 November 2026, before these Practice 14 changes; it is not evidence for the current source and is not used as the comparison measurement.
- `keytool` and `adb` are not available on PATH (only the Java launcher is found). No Android device/emulator interface was available. No upload key, key properties, release APK, symbols, certificate output, or AAB were created.
- `rg -n 'fromEnvironment' lib` shows only `lib/core/env.dart`. `android/key.properties` and `*.jks` are ignored by Git; `git ls-files` reports no tracked keystore or properties file.
- Manifest INTERNET permission, application ID/namespace/version sourcing, and Android/iOS display name were checked by reading the final configuration. No emulator or physical phone is available in this workspace, so runtime environment, offline, permission, rotation, icon, and splash behavior remain unverified.

The earlier Practice 12 README's verification notes describe that practice's previous state and are not used as proof for Practice 14.

