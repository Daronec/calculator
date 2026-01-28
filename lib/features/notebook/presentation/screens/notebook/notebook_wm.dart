import 'package:auto_route/auto_route.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:calc/features/notebook/di/notebook_scope.dart';
import 'package:calc/features/notebook/domain/app_mode.dart';
import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/domain/entities/note_type.dart';
import 'dart:typed_data';

import 'package:calc/features/notebook/domain/services/journal_pdf_service.dart';
import 'package:calc/features/notebook/domain/services/note_transformer.dart';
import 'package:calc/features/notebook/domain/services/no_speech_service.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/notebook_model.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/notebook_screen.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

/// DI factory for [NotebookWM].
/// 
/// Примечание: appMode должен совпадать с тем, что использовался при создании scope.
/// В MVP используем AppMode.normal по умолчанию.
NotebookWM defaultNotebookWMFactory(BuildContext context) {
  final scope = context.read<INotebookScope>();
  final snackController = SnackQueueProvider.of(context);
  
  // Для MVP используем normal по умолчанию
  // В будущем можно получать из scope или хранилища синхронно
  final appMode = AppMode.normal;

  return NotebookWM(
    NotebookModel(repository: scope.repository, appMode: appMode),
    snackController: snackController,
    speechService: scope.speechService,
    journalPdfService: scope.journalPdfService,
  );
}

/// Interface for [NotebookWM].
abstract interface class INotebookWM implements IBaseWidgetModel {
  /// Список заметок
  ValueNotifier<List<Note>> get notes;

  /// Поисковый запрос
  ValueNotifier<String> get searchQuery;

  /// Загрузить заметки
  Future<void> loadNotes();

  /// Создать новую заметку
  void createNote();

  /// Редактировать заметку
  void editNote(Note note);

  /// Удалить заметку
  Future<void> deleteNote(Note note);

  /// Поиск заметок
  void searchNotes(String query);

  /// Форматирует дату и время
  String formatDateTime(DateTime dateTime);

  /// Открыть настройки единиц измерения
  void openMeasurementSettings();

  /// Преобразовать заметку в decision
  Future<void> transformToDecision(Note note, {String? additionalContent});

  /// Преобразовать заметку в constraint
  Future<void> transformToConstraint(Note note, String contextKey);

  /// Проверить, можно ли преобразовать заметку в decision
  bool canTransformToDecision(Note note);

  /// Проверить, можно ли преобразовать заметку в constraint
  bool canTransformToConstraint(Note note);

  // Voice input intentionally removed.

  /// Получить текущий режим приложения
  AppMode get appMode;

  /// Экспортировать журнал в PDF и поделиться
  Future<void> exportJournalToPdf();
}

/// {@template notebook_wm.class}
/// [WidgetModel] for [NotebookScreen].
/// {@endtemplate}
final class NotebookWM extends BaseWidgetModel<NotebookScreen, NotebookModel> implements INotebookWM {

  @override
  late final ValueNotifier<List<Note>> notes = ValueNotifier<List<Note>>([]);

  @override
  late final ValueNotifier<String> searchQuery = ValueNotifier<String>('');

  /// SpeechService для голосового ввода (заглушка - голосовой ввод отключен)
  // Voice input intentionally removed - field kept for interface compatibility
  // ignore: unused_field
  final NoSpeechService _speechService;

  /// JournalPdfService для экспорта журнала
  final JournalPdfService _journalPdfService;

  /// Флаг disposed для защиты от использования после dispose
  bool _disposed = false;

  @override
  AppMode get appMode => model.appMode;

  /// {@macro notebook_wm.class}
  NotebookWM(
    super._model, {
    required super.snackController,
    required NoSpeechService speechService,
    required JournalPdfService journalPdfService,
  })  : _speechService = speechService,
        _journalPdfService = journalPdfService;

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    loadNotes();
  }

  @override
  Future<void> loadNotes() async {
    if (_disposed) return;
    debugPrint('NotebookWM: загружаем заметки');
    final loadedNotes = await model.getAllNotes();
    if (_disposed) return;
    notes.value = loadedNotes;
  }

  @override
  void createNote() {
    debugPrint('NotebookWM: PUSH NoteEditorRoute - начало');
    try {
      final route = NoteEditorRoute(
        type: NoteType.todo, // По умолчанию todo для быстрых заметок
      );
      debugPrint('NotebookWM: создан NoteEditorRoute, пушим...');
      context.router.push(route).then((result) {
        // Обновляем список заметок после возврата из редактора
        // result может быть null или true (если заметка была сохранена)
        if (!_disposed && context.mounted) {
          loadNotes();
          // Показываем уведомление на экране списка заметок, если заметка была сохранена
          if (result == true) {
            snackController.addSnack(
              'Заметка сохранена',
              messageType: SnackMessageType.success,
            );
          }
        }
      });
      debugPrint('NotebookWM: context.router.push() выполнен без исключений');
    } catch (e, stackTrace) {
      debugPrint('NotebookWM: ❌ ОШИБКА при открытии экрана: $e');
      debugPrint('NotebookWM: stack trace: $stackTrace');
      snackController.addSnack(
        l10n.errorOpeningNoteEditor(e.toString()),
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  void editNote(Note note) {
    debugPrint('NotebookWM: редактируем заметку: ${note.title}');
    try {
      context.router.push(
        NoteEditorRoute(
          noteId: note.id,
          type: note.type,
          contextKey: note.contextKey,
        ),
      ).then((result) {
        // Обновляем список заметок после возврата из редактора
        // result может быть null или true (если заметка была сохранена)
        if (!_disposed && context.mounted) {
          loadNotes();
          // Показываем уведомление на экране списка заметок, если заметка была сохранена
          if (result == true) {
            snackController.addSnack(
              'Заметка сохранена',
              messageType: SnackMessageType.success,
            );
          }
        }
      });
      debugPrint('NotebookWM: экран редактирования заметки открыт');
    } catch (e, stackTrace) {
      debugPrint('NotebookWM: ошибка открытия экрана: $e');
      debugPrint('NotebookWM: stack trace: $stackTrace');
      snackController.addSnack(
        l10n.errorOpeningNoteEditor(e.toString()),
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  Future<void> deleteNote(Note note) async {
    if (_disposed) return;
    debugPrint('NotebookWM: удаляем заметку: ${note.title}');
    await model.deleteNote(note.id);
    if (_disposed) return;
    await loadNotes();
  }

  @override
  void searchNotes(String query) {
    if (_disposed) return;
    debugPrint('NotebookWM: поиск заметок по запросу: $query');
    searchQuery.value = query;

    if (query.isEmpty) {
      loadNotes();
    } else {
      _performSearch(query);
    }
  }


  /// Выполняет поиск заметок
  Future<void> _performSearch(String query) async {
    if (_disposed) return;
    final searchResults = await model.searchNotes(query);
    if (_disposed) return;
    notes.value = searchResults;
  }

  @override
  String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return l10n.daysAgo(difference.inDays);
    } else if (difference.inHours > 0) {
      return l10n.hoursAgo(difference.inHours);
    } else if (difference.inMinutes > 0) {
      return l10n.minutesAgo(difference.inMinutes);
    } else {
      return l10n.justNow;
    }
  }

  @override
  void openMeasurementSettings() {
    debugPrint('NotebookWM: открываем настройки единиц измерения');
    
    // Навигация к настройкам единиц измерения
    context.router.push(MeasurementSettingsRoute());
  }


  @override
  Future<void> transformToDecision(Note note, {String? additionalContent}) async {
    debugPrint('NotebookWM: преобразуем заметку в decision: ${note.title}');

    // Проверяем, что преобразование возможно
    if (!canTransformToDecision(note)) {
      snackController.addSnack(
        'Невозможно преобразовать эту заметку в decision',
        messageType: SnackMessageType.error,
      );
      return;
    }

    // Проверяем, что не в Field Mode
    if (model.appMode == AppMode.field) {
      snackController.addSnack(
        'Преобразование заметок доступно только в обычном режиме',
        messageType: SnackMessageType.error,
      );
      return;
    }

    // Показываем диалог подтверждения
    final confirmed = await _showDecisionConfirmationDialog();
    if (!confirmed) {
      return;
    }

    try {
      // Преобразуем заметку
      final transformedNote = NoteTransformer.transformToDecision(
        note: note,
        additionalContent: additionalContent,
      );

      // Сохраняем
      await model.saveNote(transformedNote);
      snackController.addSnack(
        'Заметка преобразована в решение',
        messageType: SnackMessageType.success,
      );

      // Обновляем список
      await loadNotes();
    } catch (e) {
      snackController.addSnack(
        'Ошибка преобразования: $e',
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  Future<void> transformToConstraint(Note note, String contextKey) async {
    debugPrint('NotebookWM: преобразуем заметку в constraint: ${note.title}');

    // Проверяем, что преобразование возможно
    if (!canTransformToConstraint(note)) {
      snackController.addSnack(
        'Невозможно преобразовать эту заметку в constraint',
        messageType: SnackMessageType.error,
      );
      return;
    }

    // Проверяем, что не в Field Mode
    if (model.appMode == AppMode.field) {
      snackController.addSnack(
        'Преобразование заметок доступно только в обычном режиме',
        messageType: SnackMessageType.error,
      );
      return;
    }

    if (contextKey.trim().isEmpty) {
      snackController.addSnack(
        'Требуется указать контекст для constraint',
        messageType: SnackMessageType.error,
      );
      return;
    }

    try {
      // Преобразуем заметку
      final transformedNote = NoteTransformer.transformToConstraint(
        note: note,
        contextKey: contextKey,
      );

      // Сохраняем
      await model.saveNote(transformedNote);
      snackController.addSnack(
        'Заметка преобразована в ограничение',
        messageType: SnackMessageType.success,
      );

      // Обновляем список
      await loadNotes();
    } catch (e) {
      snackController.addSnack(
        'Ошибка преобразования: $e',
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  bool canTransformToDecision(Note note) {
    return NoteTransformer.canTransformToDecision(note);
  }

  @override
  bool canTransformToConstraint(Note note) {
    return NoteTransformer.canTransformToConstraint(note);
  }

  /// Показать диалог подтверждения преобразования в decision
  Future<bool> _showDecisionConfirmationDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Фиксация решения'),
        content: const Text(
          'Вы фиксируете инженерное решение.\n\n'
          'После этого изменение будет ограничено.\n\n'
          'Продолжить?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Преобразовать'),
          ),
        ],
      ),
    ) ?? false;
  }

  // Voice input intentionally removed.
  Future<void> startVoiceInput({String? contextKey}) async {
    // Voice input intentionally removed.
  }

  Future<void> stopVoiceInput() async {
    // Voice input intentionally removed.
  }

  @override
  Future<void> exportJournalToPdf() async {
    try {
      debugPrint('NotebookWM: экспортируем журнал в PDF');

      // Получаем все заметки
      final allNotes = await model.getAllNotes();

      if (allNotes.isEmpty) {
        snackController.addSnack(
          'Нет заметок для экспорта',
          messageType: SnackMessageType.warning,
        );
        return;
      }

      // Генерируем PDF
      final pdfBytesList = await _journalPdfService.generatePdf(allNotes);
      final pdfBytes = Uint8List.fromList(pdfBytesList);

      // Формируем имя файла с датой
      final dateFormat = DateFormat('yyyy-MM-dd');
      final fileName = 'journal_${dateFormat.format(DateTime.now())}.pdf';

      // Показываем share sheet
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: fileName,
      );

      snackController.addSnack(
        'Журнал экспортирован',
        messageType: SnackMessageType.success,
      );
    } catch (e) {
      debugPrint('NotebookWM: ошибка экспорта PDF: $e');
      snackController.addSnack(
        'Ошибка экспорта: ${e.toString()}',
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    notes.dispose();
    searchQuery.dispose();
    super.dispose();
  }
}
