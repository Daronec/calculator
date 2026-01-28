import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/domain/entities/note_input_source.dart';
import 'package:calc/features/notebook/domain/entities/note_type.dart';
import 'package:calc/features/notebook/domain/repositories/i_notebook_repository.dart';
import 'package:elementary/elementary.dart';

/// {@template note_editor_model.class}
/// [ElementaryModel] для [NoteEditorScreen].
/// 
/// Модель думает, UI отображает.
/// Содержит логику работы с типами заметок, валидацией и автогенерацией.
/// {@endtemplate}
final class NoteEditorModel extends ElementaryModel {
  final INotebookRepository _repository;

  /// Тип заметки
  NoteType? _type;

  /// Источник ввода
  NoteInputSource? _source;

  /// Контекстный ключ
  String? _contextKey;

  /// {@macro note_editor_model.class}
  NoteEditorModel({
    required INotebookRepository repository,
    super.errorHandler,
  }) : _repository = repository;

  /// Установить параметры редактора
  void setEditorParams({
    NoteType? type,
    NoteInputSource? source,
    String? contextKey,
  }) {
    _type = type;
    _source = source;
    _contextKey = contextKey;
  }

  /// Получить тип заметки
  NoteType? get type => _type;

  /// Получить источник ввода
  NoteInputSource? get source => _source;

  /// Получить контекстный ключ
  String? get contextKey => _contextKey;

  /// Проверить, можно ли сохранить заметку
  /// 
  /// Для constraint требуется contextKey.
  bool canSaveNote({
    required NoteType type,
    String? contextKey,
  }) {
    if (type == NoteType.constraint && (contextKey == null || contextKey.isEmpty)) {
      return false;
    }
    return true;
  }

  /// Сохранить заметку
  Future<void> saveNote(Note note) async {
    final result = await _repository.saveNote(note);
    result.when(
      (_) {},
      error: (failure) => throw Exception(failure.toString()),
    );
  }

  /// Репозиторий (для доступа из WM)
  INotebookRepository get repository => _repository;
}
