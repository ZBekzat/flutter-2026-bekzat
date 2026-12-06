## Pre-release checklist

- [x] App identity configured: `applicationId` and namespace in `android/app/build.gradle.kts`.
- [x] Version configured: `1.0.1+2` in `pubspec.yaml`.
- [x] About/license page implemented: `lib/screens/about_screen.dart`.
- [x] Compile-time environments configured: `lib/core/env.dart`, `env/*.json`.
- [x] Offline fake data configured: `FakeUserRepository`, two users.
- [x] Main manifest network permission present: `AndroidManifest.xml`.
- [x] Display name configured: Android manifest and iOS `Info.plist`.
- [ ] Icon and splash platform resources generated: artwork/config in `assets/branding/` and `pubspec.yaml`; generators still need to run.
- [x] Signing key exclusions present: `.gitignore`.
- [ ] Upload keystore created and certificate inspected: requires local password entry.
- [ ] Signed ABI-split APK measured and matching symbols archived: requires signing key and release build.
- [ ] Production AAB generated: requires signing key and Flutter toolchain.
- [ ] Real-phone install and offline, camera-denial, rotation, and About checks completed.
- [ ] GitHub Release `v1.0.1` published and genuine About/release screenshots captured.


## Prepare the Git submission

Review the staged file list before committing; exclude `android/key.properties`, keystores, build output, and symbols. These commands prepare a local commit and do not push it:

```powershell
git add Practice_12
git diff --cached --check
git diff --cached --stat
git commit -m "Complete Practice 14 release preparation"
```

Push and GitHub Release publication remain manual actions after review and approval.
