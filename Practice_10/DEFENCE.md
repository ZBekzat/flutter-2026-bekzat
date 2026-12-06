# Practice 10 oral defence guide

Line references below are for the final formatted files in this project. If source edits are made later, regenerate the references with `Select-String` or `rg -n` before the defence.

## English: file map and code locations

| File | Purpose and key locations |
|---|---|
| `lib/api/fake_api.dart` | `Student`, `NoConnectionException`, and six seed records: lines 3-20. `FakeApi`: 22-42. `fetchStudents()`: 30-36. `save()`: 38-41. Shared save counter: 28. |
| `lib/api/countdown.dart` | `countdown(int from)` async generator and tick logging: lines 3-9. |
| `lib/widgets/loading_view.dart` | Centered progress indicator and loading label: lines 3вЂ“17. |
| `lib/widgets/error_view.dart` | Error label and Retry button: lines 3-19. |
| `lib/widgets/empty_view.dart` | Empty state: lines 3вЂ“10. |
| `lib/widgets/student_list.dart` | ListView/ListTile, compact density, missing GPA dash: lines 5вЂ“24. |
| `lib/students_screen.dart` | State fields: lines 18-22. `initState()` starts `_load()` without awaiting: 25-28. `_load()` and its two `mounted` guards: 30-43 (guards at 37 and 40). Ordered four states: 64-74. Reload action: 76-86. Save handler, SnackBar, and `finally`: 45-61. Save button and spinner: 88-100. |
| `lib/students_future_screen.dart` | Stored Future and switch state: 16-19. Future initialized in `initState()`: 22-25. Retry assigns a new Future: 27-32. FutureBuilder branches: 51-62. Switch: 44-49. Reload action calls `_retry()`: 39-43. |
| `lib/countdown_screen.dart` | StreamBuilder Version A: 54-60. Manual subscription Version B: 18 and 23-26. Cancellation in `dispose()`: 29-32. Segmented selector: 41-49. |
| `lib/main.dart` | App startup: lines 9-11. Home navigation and Navigator routes: 24-65. Labels: 35, 44, and 53. |
| `analysis_options.yaml` | `unawaited_futures: true`: line 10. |

### Key distinctions

- A **Future** represents one eventual result; a **Stream** can deliver a sequence of results over time.
- `async` marks a function whose execution can suspend and whose result is represented by a Future (or Stream for `async*`). `await` pauses that function until a Future completes while allowing the event loop to continue.
- `Future.delayed` schedules completion later without blocking the isolate. `sleep()` blocks the isolate, so frames and other events cannot run until it returns.
- Manual loading stores loading, data, and error states in the widget and lets the app define transitions. FutureBuilder maps one stored Future into an `AsyncSnapshot` and rebuilds for its state changes.
- `mounted` checks whether a `State` is still in the widget tree. `context.mounted` checks whether that particular `BuildContext` is still valid after an async gap.
- StreamBuilder subscribes and unsubscribes as part of its widget lifecycle. StreamSubscription is an explicit handle for a manually managed listener.
- `listen()` starts receiving stream events and returns a StreamSubscription. `cancel()` stops that listener and lets an async generator stop when it is no longer needed.
- `try/catch` handles exceptions broadly. `on StateError catch (e)` handles the expected exception type while exposing its message.
- `setState()` tells Flutter that manually held state changed. FutureBuilder instead rebuilds from the Future's `AsyncSnapshot`; the code should not duplicate those snapshot states in another set of fields.
- Creating a Future in `build()` can repeat the request on every rebuild. Storing it in a field keeps ordinary rebuilds attached to the same operation; Retry deliberately replaces it.

### Possible instructor questions

1. **Why does the fake API wait?** To model network latency using a nonblocking two-second Future delay.
2. **Which records are returned?** Six constant seed students with names, groups, and nullable GPA values.
3. **When does fetch fail?** Every third call, after the delay.
4. **What does `implements Exception` mean here?** The custom class satisfies the Exception interface and can be thrown and caught as an error.
5. **Why is `initState()` not async?** Flutter lifecycle methods are synchronous; it starts `_load()` without making the framework wait.
6. **Why use `unawaited()` for `_load()`?** The load continues asynchronously by design, and the explicit wrapper documents that it is intentionally not awaited by `initState()`.
7. **Why clear both fields at the start of `_load()`?** A retry should immediately return the UI to loading and clear stale data or error state.
8. **Why check `mounted` after the fetch?** The user may leave the screen before the Future completes, making `setState()` invalid.
9. **Why check `mounted` in the catch too?** An error can arrive after the same screen disposal as a successful result.
10. **What are the four states?** Error, loading, empty data, and nonempty data, checked in that order.
11. **How is missing GPA shown?** The student list uses an em dash when `gpa` is null.
12. **Why store the Future for FutureBuilder?** So a switch rebuild reuses the existing request instead of starting another one.
13. **When is a new Future allowed?** In `_retry()`, where the user explicitly requests a new attempt.
14. **Does the compact switch reload students?** No. It changes only `_compact` and tile density while retaining `_future`.
15. **What is `AsyncSnapshot`?** FutureBuilder's description of the Future state and its available data or error.
16. **What does `async*` do?** It defines an asynchronous generator that returns a Stream and can emit values using `yield`.
17. **Why does the countdown wait before each yield?** Each integer is emitted after a one-second delay.
18. **How does Version A stop?** StreamBuilder disposes its managed stream subscription when removed.
19. **How does Version B stop?** Its State cancels the explicit StreamSubscription in `dispose()`.
20. **Why disable Save during a request?** To prevent overlapping saves from rapid taps and show that work is in progress.
21. **When does Save navigate back?** Only after the awaited save succeeds and the captured context remains mounted.
22. **Where does a failed save appear?** As a SnackBar containing the StateError message.
23. **Why is there a `finally` block?** It restores `_saving` after success or failure, if the State is still mounted.
24. **What does `unawaited_futures` catch?** Common accidental dropped Future expressions, such as launching a Future without handling it.
25. **Why can Future.delayed coexist with animation?** It yields control to the event loop instead of blocking the UI isolate.

## Русский: файлы и расположение кода

| Файл | Назначение и важные строки |
|---|---|
| `lib/api/fake_api.dart` | `Student`, `NoConnectionException`, and six seed records: lines 3-20. `FakeApi`: 22-42. `fetchStudents()`: 30-36. `save()`: 38-41. Shared save counter: 28. |
| `lib/api/countdown.dart` | `countdown(int from)` async generator and tick logging: lines 3-9. |
| `lib/widgets/loading_view.dart` | Индикатор загрузки и подпись: 3–17. |
| `lib/widgets/error_view.dart` | Error label and Retry button: lines 3-19. |
| `lib/widgets/empty_view.dart` | Экран пустого списка: 3–10. |
| `lib/widgets/student_list.dart` | `ListView`, `ListTile`, компактность и тире вместо отсутствующего GPA: 5–24. |
| `lib/students_screen.dart` | State fields: lines 18-22. `initState()` starts `_load()` without awaiting: 25-28. `_load()` and its two `mounted` guards: 30-43 (guards at 37 and 40). Ordered four states: 64-74. Reload action: 76-86. Save handler, SnackBar, and `finally`: 45-61. Save button and spinner: 88-100. |
| `lib/students_future_screen.dart` | Stored Future and switch state: 16-19. Future initialized in `initState()`: 22-25. Retry assigns a new Future: 27-32. FutureBuilder branches: 51-62. Switch: 44-49. Reload action calls `_retry()`: 39-43. |
| `lib/countdown_screen.dart` | StreamBuilder Version A: 54-60. Manual subscription Version B: 18 and 23-26. Cancellation in `dispose()`: 29-32. Segmented selector: 41-49. |
| `lib/main.dart` | App startup: lines 9-11. Home navigation and Navigator routes: 24-65. Labels: 35, 44, and 53. |
| `analysis_options.yaml` | `unawaited_futures: true`: line 10. |

### Ключевые различия

- **Future** возвращает один результат в будущем; **Stream** передаёт последовательность событий.
- `async` разрешает функции приостанавливаться и возвращать Future. `await` ждёт завершения Future внутри этой функции, не блокируя цикл событий.
- `Future.delayed` планирует завершение позже и не блокирует интерфейс. `sleep()` блокирует изолят, поэтому кадры и другие события ждут.
- Ручная загрузка хранит состояния в полях виджета. FutureBuilder получает состояние операции через `AsyncSnapshot`.
- `mounted` проверяет, находится ли `State` в дереве виджетов. `context.mounted` проверяет пригодность конкретного `BuildContext` после асинхронной паузы.
- StreamBuilder управляет подпиской автоматически. С `StreamSubscription` разработчик управляет подпиской вручную.
- `listen()` начинает получать события и возвращает подписку. `cancel()` прекращает получение событий.
- `try/catch` ловит ошибки в целом. `on StateError catch (e)` обрабатывает ожидаемый тип ошибки.
- `setState()` сообщает Flutter об изменении ручного состояния. FutureBuilder обновляется по `AsyncSnapshot`.
- Future не следует создавать в `build()`: повторная сборка может запустить повторный запрос. Сохранённый Future переиспользуется, а при Retry заменяется явно.

### Возможные вопросы преподавателя

1. **Зачем API делает задержку?** Чтобы имитировать сетевое ожидание без блокировки приложения.
2. **Когда `fetchStudents()` выдаёт ошибку?** При каждом третьем вызове после задержки.
3. **Сколько студентов в данных?** Шесть записей с именем, группой и GPA, который может отсутствовать.
4. **Почему `initState()` не асинхронный?** Flutter ожидает синхронный метод жизненного цикла; он запускает `_load()` без ожидания.
5. **Зачем очищать состояния перед загрузкой?** Чтобы при повторе сразу показать загрузку без старых данных и ошибки.
6. **Почему проверяется `mounted` после `await`?** Экран мог закрыться до завершения запроса.
7. **Зачем проверка в `catch`?** Ошибка тоже может прийти после закрытия экрана.
8. **Какие четыре состояния отображаются?** Ошибка, загрузка, пустой список и список студентов.
9. **Как показывается отсутствующий GPA?** Вместо него выводится длинное тире.
10. **Зачем Future хранится в поле?** Чтобы обычная перестройка не запускала повторный запрос.
11. **Когда создаётся новый Future?** При явном нажатии Retry.
12. **Переключатель компактного списка делает запрос заново?** Нет, меняет только плотность строк.
13. **Что содержит `AsyncSnapshot`?** Текущее состояние Future, его данные или ошибку.
14. **Что делает `async*`?** Создаёт асинхронный генератор Stream с возможностью `yield`.
15. **Почему счётчик ждёт до каждого значения?** Чтобы выдавать новое число раз в секунду.
16. **Как останавливается версия A?** StreamBuilder автоматически закрывает подписку при удалении виджета.
17. **Как останавливается версия B?** Подписка отменяется в `dispose()`.
18. **Почему кнопка Save блокируется?** Чтобы быстрые нажатия не создавали параллельные сохранения.
19. **Когда выполняется возврат назад после Save?** Только после успешного сохранения и проверки `context.mounted`.
20. **Как показывается ошибка Save?** Через SnackBar с сообщением `StateError`.
21. **Зачем `finally`?** Чтобы сбросить `_saving` и при успехе, и при ошибке, если State ещё существует.
22. **Что проверяет `unawaited_futures`?** Случайно отброшенные Future, которые не ожидаются и не обрабатываются.
