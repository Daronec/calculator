import 'package:shared_preferences/shared_preferences.dart';

/// {@template language_settings_storage.class}
/// Хранилище для настроек языка приложения.
/// {@endtemplate}
class LanguageSettingsStorage {
  static const String _languageCodeKey = 'language_code';

  /// Получить код языка
  Future<String?> getLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageCodeKey);
  }

  /// Установить код языка
  Future<void> setLanguageCode(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageCodeKey, languageCode);
  }
}

