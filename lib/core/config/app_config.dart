/// Compile with `--dart-define=BACKEND_URL=https://api.example.com` per environment.
abstract final class AppConfig {
  static const String backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const Duration requestTimeout = Duration(seconds: 20);
  static const int searchResultLimit = 10;
}
