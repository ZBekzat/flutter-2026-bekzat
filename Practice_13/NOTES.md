# Practice 13 notes

## Dependency direction and injection

Screens depend on feature models; models depend on the `UserRepository` interface. `HttpUserRepository` adapts `ApiClient` and optional cache storage. Core API code does not depend on feature UI. `main.dart` creates the concrete API, repository, and models once and connects them with providers. `AuthModel` receives `SecureStore`; `SettingsModel` receives `SharedPreferencesAsync`.

Constructor injection lets tests supply a deterministic fake repository or a `MockClient` without opening a network connection. The fake returns two Dart-created users and can simulate offline errors.

Extracted widgets are preferable to private build methods because they can be `const`, get their own rebuild scope, appear separately in DevTools, and be tested independently.

## Stack trace reproduction and fix

The server contract requires `address.geo.lat` to be a JSON string. The regression test supplies a numeric `lat` (`-37.3159`) and confirms that `Geo.fromJson` throws `TypeError`; the repository test then confirms the application boundary maps it to `BadResponseException('users: lat is not a String')`.

The supplied checkout does not have an available running Flutter device or application runner, and an actual app-runner stack trace with device line/column data was not captured. I have not fabricated a trace. The expected failing call path before boundary handling is `UsersModel.load()` → `HttpUserRepository.getAll()` → `User.fromJson` → `Address.fromJson` → `Geo.fromJson`, followed by asynchronous suspension while propagating the error. The contract violation is the numeric `lat` belonging to the malformed response user (id 1 in the regression fixture). The regression is documented, but the requested live crash trace remains unverified.

The fix belongs in the repository because the server sent invalid data. The model parser keeps its explicit contract and the repository translates that external contract violation into an application-level bad-response error.
