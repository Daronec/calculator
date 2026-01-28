import 'package:calc/features/notebook/domain/app_mode.dart';
import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/domain/entities/note_type.dart';
import 'package:calc/features/notebook/domain/repositories/i_notebook_repository.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/foundation.dart';

/// {@template notebook_model.class}
/// [ElementaryModel] for [NotebookScreen].
/// 
/// Модель думает, UI отображает.
/// Вся логика работы с заметками (фильтрация, группировка) находится здесь.
/// {@endtemplate}
final class NotebookModel extends ElementaryModel {
  final INotebookRepository _repository;

  /// Режим работы приложения (normal / field)
  AppMode _appMode = AppMode.normal;

  /// {@macro notebook_model.class}
  NotebookModel({
    required INotebookRepository repository,
    super.errorHandler,
    AppMode appMode = AppMode.normal,
  })  : _repository = repository,
        _appMode = appMode;

  /// Репозиторий для работы с заметками
  INotebookRepository get repository => _repository;

  /// Установить режим работы приложения
  void setAppMode(AppMode mode) {
    _appMode = mode;
  }

  /// Получить режим работы приложения
  AppMode get appMode => _appMode;

  /// Получает все заметки
  Future<List<Note>> getAllNotes() async {
    debugPrint('NotebookModel: запрашиваем все заметки');
    final result = await _repository.getAllNotes();
    return result.map(
      (notes) {
        debugPrint('NotebookModel: получено ${notes.length} заметок');
        return notes;
      },
      failed: (error) {
        debugPrint('NotebookModel: ошибка получения заметок: $error');
        return <Note>[];
      },
    );
  }

  /// Сохраняет заметку
  Future<void> saveNote(Note note) async {
    debugPrint('NotebookModel: сохраняем заметку: ${note.title}');
    final result = await _repository.saveNote(note);
    result.when(
      (data) => debugPrint('NotebookModel: заметка сохранена'),
      error: (error) => debugPrint('NotebookModel: ошибка сохранения заметки: $error'),
    );
  }

  /// Удаляет заметку
  Future<void> deleteNote(String id) async {
    debugPrint('NotebookModel: удаляем заметку с ID: $id');
    final result = await _repository.deleteNote(id);
    result.when(
      (data) => debugPrint('NotebookModel: заметка удалена'),
      error: (error) => debugPrint('NotebookModel: ошибка удаления заметки: $error'),
    );
  }

  /// Поиск заметок
  Future<List<Note>> searchNotes(String query) async {
    debugPrint('NotebookModel: поиск заметок по запросу: $query');
    final result = await _repository.searchNotes(query);
    return result.map(
      (notes) {
        debugPrint('NotebookModel: найдено ${notes.length} заметок');
        return notes;
      },
      failed: (error) {
        debugPrint('NotebookModel: ошибка поиска заметок: $error');
        return <Note>[];
      },
    );
  }
}

/// Проекции для NotebookModel.
/// 
/// Позволяют получать заметки по типам без дублирования логики в UI.
extension NotebookProjections on NotebookModel {
  /// Получить все заметки с учётом режима приложения
  Future<List<Note>> getVisibleNotes() async {
    final allNotes = await getAllNotes();
    return _filterByAppMode(allNotes);
  }

  /// Временные рабочие заметки (todo)
  Future<List<Note>> get todos async {
    final allNotes = await getAllNotes();
    return allNotes.where((n) => n.type == NoteType.todo).toList();
  }

  /// Зафиксированные решения (decision)
  Future<List<Note>> get decisions async {
    final allNotes = await getAllNotes();
    return allNotes.where((n) => n.type == NoteType.decision).toList();
  }

  /// Ограничения и допущения (constraint)
  Future<List<Note>> get constraints async {
    final allNotes = await getAllNotes();
    return allNotes.where((n) => n.type == NoteType.constraint).toList();
  }

  /// Вопросы без ответа (question)
  Future<List<Note>> get questions async {
    final allNotes = await getAllNotes();
    return allNotes.where((n) => n.type == NoteType.question).toList();
  }

  /// Поведение интерфейса (ux)
  Future<List<Note>> get uxNotes async {
    final allNotes = await getAllNotes();
    return allNotes.where((n) => n.type == NoteType.ux).toList();
  }

  /// Контекстные заметки
  /// 
  /// Возвращает заметки, относящиеся к указанному контексту.
  /// Примеры контекстов: 'pipe', 'material', 'pressure_calc', 'context_zone', 'hydraulics'.
  Future<List<Note>> notesForContext(String contextKey) async {
    final allNotes = await getAllNotes();
    return allNotes
        .where((n) => n.contextKey == contextKey)
        .toList();
  }

  /// Фильтрация заметок по режиму приложения
  List<Note> _filterByAppMode(List<Note> notes) {
    if (appMode == AppMode.field) {
      // В Field Mode показываем только todo, question, constraint
      return notes.where((n) =>
          n.type == NoteType.todo ||
          n.type == NoteType.question ||
          n.type == NoteType.constraint).toList();
    }
    // В normal режиме показываем все заметки
    return notes;
  }
}
