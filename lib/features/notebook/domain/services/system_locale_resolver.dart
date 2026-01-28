import 'dart:ui';

/// Резолвер языка системы для автоматического выбора модели Vosk.
/// 
/// Определяет язык системы на основе PlatformDispatcher и возвращает
/// языковой код (например, 'ru', 'en').
class SystemLocaleResolver {
  /// Определить языковой код системы.
  /// 
  /// Возвращает двухбуквенный код языка в нижнем регистре.
  /// 
  /// Примеры:
  /// - `ru_RU` → `ru`
  /// - `en_US` → `en`
  /// - `en_GB` → `en`
  /// - `de_DE` → `de`
  static String resolveLanguageCode() {
    final locale = PlatformDispatcher.instance.locale;
    return locale.languageCode.toLowerCase();
  }

  /// Получить полную локаль системы (язык + регион).
  /// 
  /// Возвращает строку вида 'ru_RU' или 'en_US'.
  static String resolveFullLocale() {
    final locale = PlatformDispatcher.instance.locale;
    return '${locale.languageCode}_${locale.countryCode ?? ''}';
  }
}
