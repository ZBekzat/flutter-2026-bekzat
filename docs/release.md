# Android release preparation

The current Android release configuration still signs with the debug certificate. No upload key has been created, inspected, or used. Create one locally with a private password and keep both the keystore and `android/key.properties` out of Git.

1. Generate an upload keystore with `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`.
2. Create `android/key.properties` with `storePassword`, `keyPassword`, `keyAlias=upload`, and `storeFile=../upload-keystore.jks`; never paste passwords into chat or commit them. The Gradle release build is gated on this file.
3. Update `android/app/build.gradle.kts` to load the properties and assign the upload signing config to `release`.
4. Build with the command in README and inspect the arm64 artifact using `apksigner verify --print-certs <apk>`.
5. Archive the exact arm64 APK and `build/symbols` output beneath `releases/1.0.1+2/`; record the certificate SHA-256 fingerprint.
6. Install the file on a real phone and test using mobile data, then capture the About and primary screen screenshots.
7. Attach the verified APK to an actual GitHub Release after a reviewed PR is merged. Repeat for v1.0.0 only if a matching v1.0.0 build is actually produced.

No APK, symbols, signing fingerprint, device test, PR, or GitHub Release is currently claimed by this guide.
