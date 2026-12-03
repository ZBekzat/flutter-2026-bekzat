abstract final class Env {
  static const apiHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const collectionHost = String.fromEnvironment(
    'COLLECTION_HOST',
    defaultValue: 'reading-tracker.mockapi.io',
  );
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
