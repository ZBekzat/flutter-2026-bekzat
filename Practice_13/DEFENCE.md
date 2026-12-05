# Practice 14 defence guide / Руководство к защите

Short answers are in simple English and Russian. These line numbers refer to the current final Dart/Android/iOS source files; refresh them if you edit the code again.

## Source map

| File | Feature | По-русски |
|---|---|---|
| `lib/core/env.dart:1,2,7,9` | Compile-time host/name/fake values | Здесь заданы значения окружения при сборке. |
| `lib/main.dart:19,30,45` | Startup, runtime host, and repository choice | Здесь настраивается запуск и выбирается репозиторий. |
| `lib/core/api_client.dart:11,15,22` | Configurable API host | HTTP-клиент получает адрес API через конструктор. |
| `lib/features/users/user_repository.dart:9,16,29,31` | Network/cache and fake repositories | Сетевой репозиторий использует кэш; fake даёт двух пользователей. |
| `lib/features/users/users_model.dart:6` | UI state and reload | Модель хранит состояние списка и загружает данные. |
| `lib/screens/settings_screen.dart:14,68,71,85,105,106` | About and debug host switch | Настройки открывают About и debug-переключатель адреса. |
| `lib/screens/about_screen.dart:9,12,20,30,32,33,34,38` | Package/build/environment/license details | About показывает версию, режим, окружение и лицензии. |
| `lib/features/settings/settings_model.dart:4,11,17` | Persistent preferences model | Здесь сохраняются пользовательские настройки. |
| `android/app/build.gradle.kts:7,14,25,28,29,34,35,38,51,52` | ID, Flutter versions, release signing, minification | Gradle получает версию из Flutter и выбирает release-подпись. |
| `android/app/src/main/AndroidManifest.xml:2,14` | INTERNET and Users label | Основной manifest разрешает интернет и задаёт имя Users. |
| `ios/Runner/Info.plist:9` | iOS display name | Здесь задано имя приложения для iOS. |
| `pubspec.yaml:19,41,57,58,71,78` | Version, packages, artwork generators | Здесь версия Flutter и настройки пакетов/ресурсов. |

## 30 likely questions / 30 вопросов

1. **What is applicationId? / Что такое applicationId?** The Android store/device identity for this app. / Идентификатор приложения в Android и магазине.
2. **What is namespace? / Что такое namespace?** The namespace Android Gradle uses for generated classes and resource references. / Пространство имён для сгенерированных классов и ресурсов.
3. **How are they different? / Чем они отличаются?** The application ID identifies the installed app; namespace organizes generated Android code. / applicationId идентифицирует установленное приложение, namespace относится к Android-коду.
4. **What is versionName? / Что такое versionName?** The human-readable version, here `1.0.1`. / Версия для пользователя, здесь `1.0.1`.
5. **What is versionCode? / Что такое versionCode?** The integer build sequence, here `2`. / Числовой номер сборки, здесь `2`.
6. **Why increase versionCode? / Зачем увеличивать versionCode?** Stores use it to reject older/repeated uploads and order updates. / Магазин использует его для порядка обновлений.
7. **What does package_info_plus do? / Для чего package_info_plus?** It reads the installed app's version and build metadata. / Читает версию и номер сборки установленного приложения.
8. **What is a keystore? / Что такое keystore?** A protected file that holds a signing key and certificate. / Защищённый файл с ключом подписи и сертификатом.
9. **What is an upload key? / Что такое upload key?** The key used to authenticate developer uploads to Play. / Ключ для подтверждения загрузок разработчика в Play.
10. **Why never commit the key? / Почему нельзя добавлять ключ в Git?** Anyone who gets it may sign an update for the same app identity. / Обладатель ключа может подписать обновление с тем же идентификатором.
11. **What is key.properties? / Что такое key.properties?** A local, ignored file that tells Gradle where the keystore and credentials are. / Локальный игнорируемый файл с путём и параметрами ключа.
12. **What is signingConfigs? / Что такое signingConfigs?** Gradle's named signing profiles for build variants. / Именованные профили подписи в Gradle.
13. **Debug vs release signing? / Подпись debug и release?** Debug uses a development key; release must use the private upload/release key. / Debug использует тестовый ключ, release — личный ключ публикации.
14. **What is Play App Signing? / Что такое Play App Signing?** Google protects the app-signing key; developers upload using an upload key. / Google защищает ключ приложения, разработчик загружает сборку upload-ключом.
15. **What is --dart-define? / Что такое --dart-define?** It passes a compile-time key/value into a Flutter build. / Передаёт параметр в сборку Flutter.
16. **What does String.fromEnvironment do? / Что делает String.fromEnvironment?** It reads a string define at compile time. / Читает строковый define во время компиляции.
17. **What is Env for? / Для чего Env?** It centralizes host, environment name, and fake-data mode. / Централизует адрес, имя среды и режим тестовых данных.
18. **What is USE_FAKES? / Что такое USE_FAKES?** A compile-time switch that chooses two local users instead of network data. / Переключатель на двух локальных пользователей без сети.
19. **Why only Env reads defines? / Почему только Env читает defines?** One source of truth keeps environment access easy to audit and change. / Единая точка чтения упрощает проверку конфигурации.
20. **Local, staging, production? / Local, staging и production?** Development, pre-release testing, and the live environment. / Разработка, предварительная проверка и рабочая среда.
21. **Why debug-only host switch? / Почему выбор адреса только в debug?** Testers can inspect alternate hosts without exposing a production control. / Тестировщик меняет адрес, а пользователи release не видят эту настройку.
22. **What is an adaptive icon? / Что такое adaptive icon?** Android combines foreground and background layers and applies device-specific masks. / Android объединяет передний план и фон и применяет маску устройства.
23. **What is splash screen? / Что такое splash screen?** The launch screen shown while the app starts. / Экран при запуске, пока приложение загружается.
24. **Android 12 splash behavior? / Как работает splash в Android 12?** Android controls a system splash with app icon and background. / Система показывает заставку с иконкой и фоном приложения.
25. **Why INTERNET in main manifest? / Зачем INTERNET в основном manifest?** Release and debug builds need network access for the API. / Сетевой API нужен и release, и debug сборкам.
26. **What is kReleaseMode? / Что такое kReleaseMode?** A compile-time Flutter flag true in release builds. / Константа Flutter, включённая для release-сборки.
27. **APK vs AAB? / APK и AAB?** APK installs on a device; AAB is a store package used to generate targeted APKs. / APK устанавливается напрямую; AAB магазин преобразует под устройство.
28. **What is split-per-abi? / Что такое split-per-abi?** It creates smaller APKs for separate processor architectures. / Создаёт отдельные APK для архитектур процессора.
29. **What does obfuscation do? / Что делает обфускация?** It renames Dart symbols to make code harder to inspect. / Переименовывает символы Dart, затрудняя анализ кода.
30. **Why symbols and flutter symbolize? / Зачем symbols и flutter symbolize?** Matching symbols restore readable names from an obfuscated crash trace. / Файл symbols восстанавливает имена в обфусцированном crash log.
31. **Why test a real phone? / Зачем проверять настоящий телефон?** It verifies installation, permissions, network, rotation, and device-specific behavior. / Проверяются установка, разрешения, сеть, поворот и особенности устройства.
32. **What are the fourteen checks? / Что проверяют 14 пунктов?** Identity/version, About, environments, fakes, permissions, signing, release outputs, symbols, device behavior, and screenshots; only proven items are checked in README. / Идентификатор, версия, About, среды, fake, разрешения, подпись, сборки, symbols, телефон и скриншоты; отмечаются только доказанные пункты.

## Current verification status / Текущий статус

The code/configuration is prepared, but Practice 14 commands, signed artifacts, certificate, phone checks, and publication have not been verified. Do not claim those results in the defence until completed. / Код и конфигурация подготовлены, но сборки Practice 14, сертификат, телефон и публикация пока не проверялись. Не заявляйте об этом до фактической проверки.
