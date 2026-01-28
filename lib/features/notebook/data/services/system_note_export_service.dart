import 'dart:convert';
import 'dart:typed_data';
import 'package:calc/features/notebook/domain/services/note_export_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// {@template system_note_export_service.class}
/// Реализация NoteExportService через системные возможности.
///
/// Использует share_plus для экспорта Markdown и printing для PDF.
/// {@endtemplate}
class SystemNoteExportService implements NoteExportService {
  /// Конвертировать Markdown в HTML
  String _markdownToHtml(String markdown) {
    String html = markdown;
    
    // Заголовки
    html = html.replaceAllMapped(RegExp(r'^# (.*)$', multiLine: true), (match) => '<h1>${match.group(1)}</h1>');
    html = html.replaceAllMapped(RegExp(r'^## (.*)$', multiLine: true), (match) => '<h2>${match.group(1)}</h2>');
    html = html.replaceAllMapped(RegExp(r'^### (.*)$', multiLine: true), (match) => '<h3>${match.group(1)}</h3>');
    
    // Жирный текст
    html = html.replaceAllMapped(RegExp(r'\*\*(.*?)\*\*'), (match) => '<strong>${match.group(1)}</strong>');
    
    // Курсив
    html = html.replaceAllMapped(RegExp(r'\*(.*?)\*'), (match) => '<em>${match.group(1)}</em>');
    
    // Код
    html = html.replaceAllMapped(RegExp(r'`(.*?)`'), (match) => '<code>${match.group(1)}</code>');
    
    // Ссылки
    html = html.replaceAllMapped(RegExp(r'\[([^\]]+)\]\(([^)]+)\)'), (match) => '<a href="${match.group(2)}">${match.group(1)}</a>');
    
    // Списки
    html = html.replaceAllMapped(RegExp(r'^- (.*)$', multiLine: true), (match) => '<li>${match.group(1)}</li>');
    html = html.replaceAllMapped(RegExp(r'(<li>.*?</li>)', multiLine: true), (match) => '<ul>${match.group(1)}</ul>');
    
    // Переносы строк
    html = html.replaceAll('\n', '<br>');
    
    return html;
  }

  @override
  Future<void> exportMarkdown({
    required String title,
    required String content,
    required String fileName,
  }) async {
    // Формируем Markdown документ
    final markdown = title.isNotEmpty
        ? '# $title\n\n$content'
        : content;

    // Используем share_plus для экспорта (UTF-8 кодировка)
    final bytes = utf8.encode(markdown);
    final xFile = XFile.fromData(
      Uint8List.fromList(bytes),
      mimeType: 'text/markdown',
      name: fileName,
    );

    await Share.shareXFiles([xFile]);
  }

  @override
  Future<void> exportPdf({
    required String title,
    required String content,
    required String fileName,
  }) async {
    // Конвертируем Markdown в HTML
    final html = _markdownToHtml(content);

    // Создаём PDF документ
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Заголовок
            if (title.isNotEmpty)
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            if (title.isNotEmpty) pw.SizedBox(height: 16),
            
            // Содержимое (упрощённый рендеринг HTML)
            // В реальности нужно использовать более продвинутый парсер HTML
            pw.Text(
              _htmlToPlainText(html),
              style: const pw.TextStyle(fontSize: 12),
            ),
          ];
        },
      ),
    );

    final pdfBytes = await pdf.save();

    // Используем printing для шаринга PDF
    await Printing.sharePdf(
      bytes: Uint8List.fromList(pdfBytes),
      filename: fileName,
    );
  }

  /// Упрощённая конвертация HTML в plain text для PDF
  String _htmlToPlainText(String html) {
    String text = html;
    
    // Удаляем HTML теги
    text = text.replaceAll(RegExp(r'<[^>]*>'), '');
    
    // Заменяем HTML entities
    text = text.replaceAll('&nbsp;', ' ');
    text = text.replaceAll('&lt;', '<');
    text = text.replaceAll('&gt;', '>');
    text = text.replaceAll('&amp;', '&');
    
    // Заменяем <br> на переносы строк
    text = text.replaceAll('<br>', '\n');
    
    return text;
  }
}
