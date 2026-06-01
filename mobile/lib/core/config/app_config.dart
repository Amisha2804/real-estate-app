/// App-wide configuration. Override [apiBaseUrl] per environment via
/// `--dart-define=API_BASE_URL=https://api.example.com/api/v1`.
class AppConfig {
  AppConfig._();

  static const String appName = 'EstateHub';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Android emulator → 10.0.2.2 ; iOS sim / web → localhost
    defaultValue: 'http://10.0.2.2:5000/api/v1',
  );

  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: 'http://10.0.2.2:5000',
  );

  /// Toggle to drive the UI from bundled dummy data (no backend required).
  static const bool useMockData = bool.fromEnvironment('USE_MOCK', defaultValue: true);

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
