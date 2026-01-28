/// {@template note_export_service.class}
/// Сервис для экспорта заметок.
///
/// Экспорт — чистая операция чтения.
/// Никаких side-effects, никаких сохранений.
/// {@endtemplate}
abstract class NoteExportService {
  /// Экспортировать заметку в Markdown.
  ///
  /// [title] - заголовок заметки
  /// [content] - содержимое заметки
  /// [fileName] - имя файла для экспорта
  Future<void> exportMarkdown({
    required String title,
    required String content,
    required String fileName,
  });

  /// Экспортировать заметку в PDF.
  ///
  /// [title] - заголовок заметки
  /// [content] - содержимое заметки
  /// [fileName] - имя файла для экспорта
  Future<void> exportPdf({
    required String title,
    required String content,
    required String fileName,
  });
}
