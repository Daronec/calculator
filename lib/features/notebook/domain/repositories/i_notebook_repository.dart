import 'package:calc/core/architecture/domain/entity/failure.dart';
import 'package:calc/core/architecture/domain/entity/result.dart';
import 'package:calc/features/notebook/domain/entities/draft_state.dart';
import 'package:calc/features/notebook/domain/entities/note.dart';

/// {@template i_notebook_repository.class}
/// Интерфейс репозитория для работы с заметками.
/// {@endtemplate}
abstract interface class INotebookRepository {
  /// Получает все заметки.
  Future<Result<List<Note>, Failure>> getAllNotes();

  /// Получает заметку по ID.
  Future<Result<Note?, Failure>> getNoteById(String id);

  /// Сохраняет заметку.
  Future<Result<void, Failure>> saveNote(Note note);

  /// Удаляет заметку по ID.
  Future<Result<void, Failure>> deleteNote(String id);

  /// Поиск заметок по тексту.
  Future<Result<List<Note>, Failure>> searchNotes(String query);

  /// Сохранить черновик заметки.
  ///
  /// [noteId] - ID заметки (или 'new' для новой заметки)
  /// [draft] - состояние черновика
  Future<Result<void, Failure>> saveDraft(String noteId, DraftState draft);

  /// Загрузить черновик заметки.
  ///
  /// [noteId] - ID заметки (или 'new' для новой заметки)
  /// Возвращает черновик или null, если черновик не найден.
  Future<Result<DraftState?, Failure>> loadDraft(String noteId);

  /// Очистить черновик заметки.
  ///
  /// [noteId] - ID заметки (или 'new' для новой заметки)
  Future<Result<void, Failure>> clearDraft(String noteId);
}
