import 'package:calc/core/architecture/domain/entity/failure.dart';
import 'package:calc/core/architecture/domain/entity/result.dart';
import 'package:calc/features/notebook/domain/entities/draft_state.dart';
import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/domain/repositories/i_notebook_repository.dart';

/// Фейковый репозиторий заметок для тестов.
class FakeNotebookRepository implements INotebookRepository {
  final Map<String, Note> _notes = {};
  final Map<String, DraftState> _drafts = {};

  @override
  Future<Result<List<Note>, Failure>> getAllNotes() async {
    return Result.ok(_notes.values.toList());
  }

  @override
  Future<Result<Note?, Failure>> getNoteById(String id) async {
    return Result.ok(_notes[id]);
  }

  @override
  Future<Result<void, Failure>> saveNote(Note note) async {
    _notes[note.id] = note;
    return Result.ok(null);
  }

  @override
  Future<Result<void, Failure>> deleteNote(String id) async {
    _notes.remove(id);
    return Result.ok(null);
  }

  @override
  Future<Result<List<Note>, Failure>> searchNotes(String query) async {
    final filtered = _notes.values
        .where((note) =>
            note.title.toLowerCase().contains(query.toLowerCase()) ||
            note.content.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return Result.ok(filtered);
  }

  @override
  Future<Result<void, Failure>> saveDraft(String noteId, DraftState draft) async {
    _drafts[noteId] = draft;
    return Result.ok(null);
  }

  @override
  Future<Result<DraftState?, Failure>> loadDraft(String noteId) async {
    return Result.ok(_drafts[noteId]);
  }

  @override
  Future<Result<void, Failure>> clearDraft(String noteId) async {
    _drafts.remove(noteId);
    return Result.ok(null);
  }

  /// Сбросить состояние для следующего теста.
  void reset() {
    _notes.clear();
    _drafts.clear();
  }
}
