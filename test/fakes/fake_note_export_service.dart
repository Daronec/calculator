import 'package:calc/features/notebook/domain/services/note_export_service.dart';

/// Фейковый сервис экспорта заметок для тестов.
class FakeNoteExportService extends NoteExportService {
  final List<Map<String, String>> exportedMarkdown = [];
  final List<Map<String, String>> exportedPdf = [];

  @override
  Future<void> exportMarkdown({
    required String title,
    required String content,
    required String fileName,
  }) async {
    exportedMarkdown.add({
      'title': title,
      'content': content,
      'fileName': fileName,
    });
  }

  @override
  Future<void> exportPdf({
    required String title,
    required String content,
    required String fileName,
  }) async {
    exportedPdf.add({
      'title': title,
      'content': content,
      'fileName': fileName,
    });
  }

  /// Сбросить состояние для следующего теста.
  void reset() {
    exportedMarkdown.clear();
    exportedPdf.clear();
  }
}
