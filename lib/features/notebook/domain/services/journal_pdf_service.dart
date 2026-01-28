import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/domain/entities/note_type.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Сервис для генерации PDF журнала объекта.
/// 
/// Создаёт структурированный PDF-документ из заметок инженерного журнала.
class JournalPdfService {
  /// Экспортируемые типы заметок (без ux и todo)
  static const Set<NoteType> _exportableTypes = {
    NoteType.constraint,
    NoteType.decision,
    NoteType.question,
  };

  /// Генерирует PDF документ из списка заметок.
  /// 
  /// Фильтрует заметки по экспортируемым типам и группирует их по секциям.
  Future<List<int>> generatePdf(List<Note> notes) async {
    // Фильтруем заметки для экспорта
    final exportableNotes = notes
        .where((note) => _exportableTypes.contains(note.type))
        .toList();

    // Сортируем по дате создания (новые сверху)
    exportableNotes.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Группируем по типам
    final decisions = exportableNotes
        .where((n) => n.type == NoteType.decision)
        .toList();
    final constraints = exportableNotes
        .where((n) => n.type == NoteType.constraint)
        .toList();
    final questions = exportableNotes
        .where((n) => n.type == NoteType.question)
        .toList();

    // Определяем диапазон дат
    final dateRange = _getDateRange(exportableNotes);
    final contextKey = _getContextKey(exportableNotes);

    // Создаём PDF документ
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Заголовок
            _buildHeader(contextKey, dateRange),
            pw.SizedBox(height: 24),

            // Разделитель
            pw.Divider(),
            pw.SizedBox(height: 16),

            // Секция DECISIONS
            if (decisions.isNotEmpty) ...[
              _buildSection('DECISIONS', decisions),
              pw.SizedBox(height: 16),
            ],

            // Секция CONSTRAINTS
            if (constraints.isNotEmpty) ...[
              _buildSection('CONSTRAINTS', constraints),
              pw.SizedBox(height: 16),
            ],

            // Секция QUESTIONS
            if (questions.isNotEmpty) ...[
              _buildSection('QUESTIONS', questions),
              pw.SizedBox(height: 16),
            ],

            // Подвал
            pw.Spacer(),
            _buildFooter(),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// Строит заголовок документа
  pw.Widget _buildHeader(String? contextKey, String dateRange) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Инженерный журнал',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        if (contextKey != null && contextKey.isNotEmpty)
          pw.Text(
            'Объект: $contextKey',
            style: pw.TextStyle(fontSize: 14),
          ),
        pw.Text(
          'Дата: $dateRange',
          style: pw.TextStyle(fontSize: 14),
        ),
      ],
    );
  }

  /// Строит секцию с заметками
  pw.Widget _buildSection(String title, List<Note> notes) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        ...notes.map((note) => _buildNoteItem(note)),
      ],
    );
  }

  /// Строит элемент заметки
  pw.Widget _buildNoteItem(Note note) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
    final formattedDate = dateFormat.format(note.createdAt);

    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Заголовок заметки
          if (note.title.isNotEmpty)
            pw.Text(
              note.title,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          // Содержимое заметки
          if (note.content.isNotEmpty)
            pw.Text(
              note.content,
              style: const pw.TextStyle(fontSize: 11),
            ),
          // Метаданные
          pw.SizedBox(height: 4),
          pw.Text(
            formattedDate,
            style: pw.TextStyle(
              fontSize: 9,
              color: PdfColors.grey700,
            ),
          ),
          if (note.contextKey != null && note.contextKey!.isNotEmpty)
            pw.Text(
              'Контекст: ${note.contextKey}',
              style: pw.TextStyle(
                fontSize: 9,
                color: PdfColors.grey700,
              ),
            ),
        ],
      ),
    );
  }

  /// Строит подвал документа
  pw.Widget _buildFooter() {
    final now = DateTime.now();
    final dateFormat = DateFormat('dd.MM.yyyy');
    return pw.Text(
      'Сгенерировано: ${dateFormat.format(now)}',
      style: pw.TextStyle(
        fontSize: 9,
        color: PdfColors.grey600,
      ),
    );
  }

  /// Определяет диапазон дат для заголовка
  String _getDateRange(List<Note> notes) {
    if (notes.isEmpty) {
      final now = DateFormat('dd.MM.yyyy').format(DateTime.now());
      return now;
    }

    final dates = notes.map((n) => n.createdAt).toList()..sort();
    final first = dates.first;
    final last = dates.last;

    final dateFormat = DateFormat('dd.MM.yyyy');

    if (first.year == last.year &&
        first.month == last.month &&
        first.day == last.day) {
      return dateFormat.format(first);
    }

    return '${dateFormat.format(first)} - ${dateFormat.format(last)}';
  }

  /// Определяет контекст для заголовка
  String? _getContextKey(List<Note> notes) {
    // Ищем наиболее часто встречающийся contextKey
    final contextCounts = <String, int>{};
    for (final note in notes) {
      if (note.contextKey != null && note.contextKey!.isNotEmpty) {
        contextCounts[note.contextKey!] =
            (contextCounts[note.contextKey!] ?? 0) + 1;
      }
    }

    if (contextCounts.isEmpty) {
      return null;
    }

    final mostCommon = contextCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b);

    return mostCommon.key;
  }
}

