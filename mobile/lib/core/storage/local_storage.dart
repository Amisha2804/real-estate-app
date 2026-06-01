import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper over SharedPreferences for auth tokens, theme & onboarding flag.
class LocalStorage {
  LocalStorage(this._prefs);
  final SharedPreferences _prefs;

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kThemeMode = 'theme_mode';
  static const _kOnboarded = 'onboarded';
  static const _kRole = 'role';

  String? get accessToken => _prefs.getString(_kAccessToken);
  String? get refreshToken => _prefs.getString(_kRefreshToken);
  bool get isLoggedIn => accessToken != null;
  bool get hasOnboarded => _prefs.getBool(_kOnboarded) ?? false;
  String get themeMode => _prefs.getString(_kThemeMode) ?? 'system';
  String get role => _prefs.getString(_kRole) ?? 'USER';

  Future<void> saveTokens(String access, String refresh) async {
    await _prefs.setString(_kAccessToken, access);
    await _prefs.setString(_kRefreshToken, refresh);
  }

  Future<void> saveRole(String role) => _prefs.setString(_kRole, role);

  Future<void> clearTokens() async {
    await _prefs.remove(_kAccessToken);
    await _prefs.remove(_kRefreshToken);
    await _prefs.remove(_kRole);
  }

  Future<void> setOnboarded() => _prefs.setBool(_kOnboarded, true);
  Future<void> setThemeMode(String mode) => _prefs.setString(_kThemeMode, mode);
}

/// Overridden in `main()` once SharedPreferences has been initialised.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Initialise in main()'),
);

final localStorageProvider = Provider<LocalStorage>(
  (ref) => LocalStorage(ref.watch(sharedPreferencesProvider)),
);
