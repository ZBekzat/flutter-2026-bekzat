# Lab 2 defence guide

Answers are short speaking prompts in simple English and Russian. Confirm each explanation against the current code before presenting it.

## Likely questions

1. **What is `ApiClient`?** It is the shared HTTP boundary. / Это общий слой для HTTP-запросов.
2. **Why `Uri.https`?** It builds an HTTPS URI safely from host, path and query. / Он безопасно собирает HTTPS URI из хоста, пути и параметров.
3. **What does GET do?** GET reads a resource without changing it. / GET читает ресурс и не изменяет его.
4. **What does POST do?** POST creates a resource; this client expects a successful response. / POST создаёт ресурс; клиент ожидает успешный ответ.
5. **What does PUT do?** PUT replaces or updates a resource. / PUT заменяет или обновляет ресурс.
6. **What does DELETE do?** DELETE removes a resource. / DELETE удаляет ресурс.
7. **How are status codes handled?** 401 is auth, 404 is missing, other 4xx is validation, and 5xx is server failure. / 401 — авторизация, 404 — нет ресурса, другие 4xx — ошибка данных, 5xx — ошибка сервера.
8. **Why a timeout?** A request must not wait forever; ten seconds becomes a connection error. / Запрос не должен ждать бесконечно; через десять секунд он становится ошибкой соединения.
9. **What is `SocketException`?** A low-level network failure mapped to `NoConnectionException`. / Это низкоуровневая ошибка сети, преобразованная в `NoConnectionException`.
10. **What is `TimeoutException`?** The request exceeded its time limit. / Запрос превысил лимит времени.
11. **Why sealed `ApiException`?** It gives the UI a finite set of known error types. / Sealed-класс задаёт конечный набор известных ошибок для UI.
12. **What is a repository?** It hides where data comes from and offers feature operations. / Репозиторий скрывает источник данных и предоставляет операции функции.
13. **Why both HTTP and fake repositories?** The same screen can run online or in an offline defence. / Один экран работает онлайн и на офлайн-защите.
14. **What does `MockClient` do?** It returns controlled HTTP replies without network access. / Он возвращает заданные HTTP-ответы без сети.
15. **Where is the token stored?** `SecureStore` wraps platform secure storage. / `SecureStore` использует защищённое хранилище платформы.
16. **Where is the Bearer token added?** Centrally in `ApiClient`, never in the screen. / Он централизованно добавляется в `ApiClient`, а не на экране.
17. **What does `ChangeNotifier` do?** It notifies listening widgets after state changes. / Он уведомляет виджеты после изменения состояния.
18. **What does Provider do?** It makes a notifier available to a widget subtree. / Provider передаёт notifier дереву виджетов.
19. **Difference between watch and read?** `watch` listens during build; `read` gets a value in a callback. / `watch` подписывает в build, `read` получает значение в обработчике.
20. **What does select do?** It listens only to the selected collection count for the badge. / Он подписывает бейдж только на количество элементов.
21. **What are four list states?** Loading, error, empty and data. / Это загрузка, ошибка, пустой список и данные.
22. **How does CRUD work?** Collection repository implements getAll, getById, create, update and delete. / Репозиторий реализует чтение, создание, обновление и удаление.
23. **Why JSON models?** They convert wire maps into typed Dart values and back. / Они преобразуют JSON-карты в типизированные Dart-объекты и обратно.
24. **What is nested parsing?** `CatalogueAuthor.fromJson` parses the nested author object. / `CatalogueAuthor.fromJson` разбирает вложенный объект автора.
25. **Why nullable fields?** Public API values such as year or cover can be absent. / Поля вроде года или обложки могут отсутствовать в API.
26. **How is a date parsed?** `DateTime.parse` reads the ISO date string. / `DateTime.parse` читает ISO-строку даты.
27. **What is `copyWith` for?** It creates a changed immutable model while retaining other values. / Он создаёт изменённую immutable-модель, сохраняя остальные значения.
28. **Where is form validation?** Validators are attached to each relevant form field. / Валидаторы расположены у соответствующих полей формы.
29. **Why `DropdownButtonFormField`?** It is a dropdown integrated with form validation and state. / Это список, связанный с состоянием и проверкой формы.
30. **What does `PopScope` protect?** It asks before discarding a dirty form. / Он подтверждает выход из изменённой формы.
31. **How is a date selected?** The date field opens `showDatePicker`. / Поле даты открывает `showDatePicker`.
32. **What does `RefreshIndicator` provide?** Pull down to reload a list. / Потяните список вниз, чтобы обновить данные.
33. **Why `LayoutBuilder`?** It chooses a grid for a wide catalogue viewport. / Он выбирает сетку для широкого экрана каталога.
34. **How does offline cache work?** The last catalogue response is stored in application documents and used after a connection failure. / Последний каталог хранится в документах приложения и используется при потере сети.
35. **What belongs in SharedPreferences?** Non-secret choices such as theme and filter. / Несекретные настройки: тема и фильтр.
36. **Why application documents?** It is persistent app storage, unlike a temporary cache directory. / Это постоянное хранилище приложения, не временный каталог.
37. **What does image_picker do?** It asks the platform to select a camera/gallery image. / Он открывает системный выбор камеры или галереи.
38. **What does permission_handler do?** It requests runtime permission and reports denial states. / Он запрашивает разрешение и сообщает о его статусе.
39. **Where are native photo permissions declared?** Android manifest and iOS `Info.plist`. / Они объявлены в Android manifest и iOS `Info.plist`.
40. **What is `kDebugMode`?** A compile-time Flutter flag for debug-only behavior. / Это флаг Flutter для поведения только в debug-сборке.
41. **What is `String.fromEnvironment`?** It reads a compile-time Dart define, not a runtime file. / Он читает compile-time define, а не файл во время работы.
42. **What does `USE_FAKES` do?** It selects deterministic repositories so the app runs offline. / Он включает детерминированные репозитории для работы без интернета.
43. **APK versus AAB?** APK installs directly; AAB is a publishing bundle used by stores to create APKs. / APK ставится напрямую; AAB — пакет для магазина, который формирует APK.
44. **Why protect a signing key?** It proves release identity and must remain private. / Он подтверждает автора релиза и должен храниться в секрете.
45. **Why obfuscate and keep symbols?** Obfuscation makes reverse reading harder; symbols map obfuscated traces back to code. / Обфускация затрудняет чтение, symbols помогают восстановить исходные строки стека.
46. **What does a unit test check?** A small model, repository or state rule in isolation. / Он отдельно проверяет правило модели, репозитория или состояния.
47. **What does a widget test check?** A widget's visible state and user interaction. / Он проверяет видимое состояние виджета и действия пользователя.
48. **Why use pull requests?** A teammate reviews changes before they reach main. / Напарник проверяет изменения до попадания в main.
49. **What is `git shortlog -sn`?** It counts commits by author; it does not prove PR review quality. / Он считает коммиты по авторам, но не доказывает качество ревью.
50. **What is an architecture decision record here?** A short choice with a named owner and reason in `TEAM.md`. / Это краткий выбор с владельцем и причиной в `TEAM.md`.

## Defence task quick navigation

| Task | Start here |
|---|---|
| Add catalogue field/parser/display test | `lib/features/catalogue/catalogue_book.dart`, `catalogue_detail_screen.dart`, `test/reading_tracker_test.dart` |
| Add HTTP 429 exception | `lib/core/api/api_exception.dart`, `api_client.dart`, API tests |
| Change timeout | `_send` in `lib/core/api/api_client.dart` |
| Add/change collection filter or sorting | `CollectionNotifier`, `CollectionScreen`, `SettingsNotifier` |
| Add date range validation | `_ItemFormScreenState` in `item_form_screen.dart` |
| Duplicate an item | Collection row edit action and item form arguments |
| Show cache age | `HttpCatalogueRepository` cache file/save/load methods |
| Count badge | `CollectionCountBadge` in `collection_screen.dart` |
| Test server errors | `test/reading_tracker_test.dart`, API exception mapping |
| Browser link and false result | `CatalogueDetailScreen` |
| Move a preference | `SettingsNotifier` and `SecureStore` |
| ENV and release developer switch | `lib/core/env.dart`, About screen |
| Find a defect and regression test | Start with `test/reading_tracker_test.dart`, then the related model/repository |
| Bump version/build release | `pubspec.yaml`, `docs/release.md` |

## Important implementation functions

These line references were read from the final Dart files after formatting. Re-run `rg -n 'class ApiClient|_send\(|_check\(|_decode\(|fromJson\(|Future<void> load|Future<void> main|Future<void> _save|_choosePhoto|class HttpCollectionRepository' lib` if code moves.

| File and function | Russian explanation | Simple English |
|---|---|---|
| `lib/main.dart:21`, `main()` | До запуска читает настройки и токен, создаёт зависимости и notifier-ы. | Loads settings and token, then creates the app dependencies. |
| `lib/core/api/api_client.dart:80`, `_send()` | Формирует запрос, добавляет заголовки, ограничивает время и преобразует сбой сети. | Builds a request, adds headers, applies a timeout and maps network failures. |
| `lib/core/api/api_client.dart:120`, `_check()` | Сопоставляет HTTP-статус с типом ошибки. | Maps HTTP status codes to error types. |
| `lib/core/api/api_client.dart:144`, `_decode()` | Разбирает JSON и сообщает о некорректном ответе. | Decodes JSON and reports malformed responses. |
| `lib/features/catalogue/catalogue_book.dart:27`, `CatalogueBook.fromJson()` | Разбирает поля книги и вложенного автора. | Parses book fields and the nested author. |
| `lib/features/catalogue/catalogue_repository.dart:24`, `HttpCatalogueRepository.search()` | Ищет каталог и использует кэш только при потере сети. | Searches the catalogue and uses cache only after connection failure. |
| `lib/features/catalogue/catalogue_notifier.dart:17`, `CatalogueNotifier.load()` | Управляет загрузкой, ошибкой и безопасностью устаревшего запроса. | Manages loading, errors and stale request safety. |
| `lib/features/collection/reading_item.dart:27`, `ReadingItem.fromJson()` | Разбирает запись полки и ISO дату. | Parses a shelf item and its ISO date. |
| `lib/features/collection/collection_repository.dart:13,54,72,82,92`, HTTP repository CRUD | Выполняет сетевые операции через методы GET, POST, PUT и DELETE. | Performs network reads, creates, updates and deletes. |
| `lib/features/collection/collection_notifier.dart:14`, `CollectionNotifier.load()` | Обновляет состояние списка и преобразует ошибки API. | Updates list state and maps API errors. |
| `lib/features/collection/item_form_screen.dart:195`, `_confirmDiscard()` | Подтверждает выход только при изменённой форме. | Confirms leaving only when the form is dirty. |
| `lib/features/collection/item_form_screen.dart:180,188`, form validators | Проверяют страницы и рейтинг перед сохранением. | Validate page counts and rating before save. |
| `lib/features/collection/item_form_screen.dart:217`, `_save()` | Проверяет форму, сохраняет элемент через notifier и возвращает ответ. | Validates, saves through the notifier and returns the saved item. |
| `lib/features/settings/settings_screen.dart:68`, `_choosePhoto()` | Запрашивает разрешение, выбирает и сохраняет фото в постоянный каталог. | Requests permission, selects an image and copies it to persistent storage. |
| `lib/features/collection/collection_screen.dart:148`, `CollectionCountBadge.build()` | Подписывается только на количество элементов для бейджа. | Selects only the item count for the badge. |
| `lib/features/auth/auth_notifier.dart:17`, `signIn()` | Получает токен из репозитория и сохраняет его в secure storage. | Gets a token from the repository and stores it securely. |
| `lib/features/auth/auth_repository.dart:13`, HTTP `signIn()` | Отправляет форму входа и извлекает access token ответа. | Sends login fields and extracts the access token. |
| `lib/features/settings/settings_notifier.dart:9,15`, settings setters | Сохраняет тему и фильтр в preferences. | Persists theme and filter in preferences. |
| `lib/features/profile/profile_notifier.dart:9`, `setPhoto()` | Сохраняет путь фото в preferences. | Persists the profile image path in preferences. |
| `lib/features/catalogue/catalogue_screen.dart:24,61`, screen and `_body()` | Отправляет поисковый запрос и отображает состояния списка. | Submits catalogue search and renders list states. |
| `lib/features/collection/collection_screen.dart:13,39`, screen and `_body()` | Применяет выбранный фильтр и показывает CRUD-список. | Applies the selected filter and shows the shelf list. |
| `lib/features/app.dart:19`, `ReadingTrackerApp.build()` | Выбирает Login или главный экран по наличию токена. | Selects Login or the main screen from token state. |
| `lib/features/about/about_screen.dart:11`, `AboutScreen.build()` | Показывает сведения о сборке и лицензии. | Shows build details and licences. |
