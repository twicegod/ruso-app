import 'package:shared_preferences/shared_preferences.dart';

/// Configuración persistida del usuario: URL de GitHub, intervalo de
/// notificaciones y si están activas.
class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  static const _keyGithubUrl = 'github_url';
  static const _keyIntervalMinutes = 'interval_minutes';
  static const _keyNotificationsEnabled = 'notifications_enabled';

  static const int defaultIntervalMinutes = 180;

  Future<String?> getGithubUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyGithubUrl);
  }

  Future<void> setGithubUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGithubUrl, url);
  }

  Future<int> getIntervalMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyIntervalMinutes) ?? defaultIntervalMinutes;
  }

  Future<void> setIntervalMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyIntervalMinutes, minutes);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyNotificationsEnabled) ?? false;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotificationsEnabled, enabled);
  }
}
