import 'package:calc/persistence/storage/language_settings_storage.dart';
import 'package:flutter/material.dart';

/// {@template language_settings_service.class}
/// Сервис для работы с настройками языка приложения.
/// {@endtemplate}
class LanguageSettingsService {
  final LanguageSettingsStorage _storage;

  /// {@macro language_settings_service.class}
  LanguageSettingsService(this._storage);

  /// Получить текущую локаль
  Future<Locale> getCurrentLocale() async {
    final languageCode = await _storage.getLanguageCode();
    if (languageCode != null) {
      return Locale(languageCode);
    }
    // По умолчанию возвращаем системную локаль или русскую
    return const Locale('ru');
  }

  /// Установить локаль
  Future<void> setLocale(Locale locale) async {
    await _storage.setLanguageCode(locale.languageCode);
  }

  /// Получить все доступные локали
  List<Locale> getAvailableLocales() {
    return const [
      Locale('ru'),
      Locale('en'),
    ];
  }
}

