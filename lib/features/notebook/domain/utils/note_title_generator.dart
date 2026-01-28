/// Генератор заголовков для заметок.
/// 
/// Автоматически создаёт заголовок из первых слов содержимого.
/// Используется для быстрого создания заметок без ручного ввода заголовка.
class NoteTitleGenerator {
  /// Генерирует заголовок из содержимого.
  /// 
  /// Берёт первые 5-7 слов из содержимого.
  /// Если содержимое короче, возвращает его целиком.
  /// 
  /// Примеры:
  /// - "Проверить диаметр трубы на объекте" → "Проверить диаметр трубы на объекте"
  /// - "Длинный текст с множеством слов который нужно сократить до заголовка" → "Длинный текст с множеством слов который"
  static String generateTitle(String content) {
    if (content.trim().isEmpty) {
      return 'Без названия';
    }

    // Убираем лишние пробелы и переносы строк
    final cleaned = content.trim().replaceAll(RegExp(r'\s+'), ' ');

    // Разбиваем на слова
    final words = cleaned.split(' ');

    // Берём первые 5-7 слов
    final maxWords = words.length > 7 ? 7 : (words.length > 5 ? words.length : words.length);
    final titleWords = words.take(maxWords).toList();

    // Объединяем в заголовок
    final title = titleWords.join(' ');

    // Если заголовок слишком длинный, обрезаем до 50 символов
    if (title.length > 50) {
      return '${title.substring(0, 47)}...';
    }

    return title;
  }
}

