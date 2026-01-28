import 'dart:convert';
import 'package:calc/core/architecture/data/repository/base_repository.dart';
import 'package:calc/core/architecture/domain/entity/failure.dart';
import 'package:calc/core/architecture/domain/entity/result.dart';
import 'package:calc/features/notebook/domain/entities/draft_state.dart';
import 'package:calc/features/notebook/domain/entities/note.dart' show Note;
import 'package:calc/features/notebook/domain/repositories/i_notebook_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template notebook_repository.class}
/// Реализация репозитория для работы с заметками.
/// {@endtemplate}
final class NotebookRepository extends BaseRepository implements INotebookRepository {
  final SharedPreferences _sharedPreferences;
  static const String _notesKey = 'blocknote_notes';
  static const String _draftsKey = 'blocknote_drafts';

  /// {@macro notebook_repository.class}
  NotebookRepository({
    required SharedPreferences sharedPreferences,
    required super.logWriter,
  }) : _sharedPreferences = sharedPreferences;

  @override
  Future<Result<List<Note>, Failure>> getAllNotes() {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: получаем все заметки');
      final notesJson = _sharedPreferences.getStringList(_notesKey) ?? [];
      debugPrint('BlocknoteRepository: найдено ${notesJson.length} заметок');

      final notes = notesJson
          .map((json) => Note.fromJson(jsonDecode(json)))
          .toList();

      // Сортируем по времени обновления (новые сверху)
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      debugPrint('BlocknoteRepository: возвращаем ${notes.length} заметок');
      return notes;
    });
  }

  @override
  Future<Result<Note?, Failure>> getNoteById(String id) {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: получаем заметку с ID: $id');
      final notesResult = await getAllNotes();
      
      return notesResult.map(
        (notes) {
          try {
            final note = notes.firstWhere((note) => note.id == id);
            debugPrint('BlocknoteRepository: найдена заметка: ${note.title}');
            return note;
          } catch (e) {
            debugPrint('BlocknoteRepository: заметка с ID $id не найдена');
            return null;
          }
        },
        failed: (error) => throw Exception('Ошибка получения заметки: $error'),
      );
    });
  }

  @override
  Future<Result<void, Failure>> saveNote(Note note) {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: сохраняем заметку: ${note.title}');
      final notesResult = await getAllNotes();
      
      final notes = notesResult.map(
        (existingNotes) => existingNotes,
        failed: (error) => throw Exception('Ошибка получения заметок: $error'),
      );

      // Обновляем существующую заметку или добавляем новую
      final existingIndex = notes.indexWhere((n) => n.id == note.id);
      if (existingIndex != -1) {
        notes[existingIndex] = note.copyWith(updatedAt: DateTime.now());
        debugPrint('BlocknoteRepository: обновлена существующая заметка');
      } else {
        notes.add(note);
        debugPrint('BlocknoteRepository: добавлена новая заметка');
      }

      // Сохраняем в SharedPreferences
      final notesJson = notes.map((note) => jsonEncode(note.toJson())).toList();
      await _sharedPreferences.setStringList(_notesKey, notesJson);
      debugPrint('BlocknoteRepository: сохранено ${notes.length} заметок');
    });
  }

  @override
  Future<Result<void, Failure>> deleteNote(String id) {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: удаляем заметку с ID: $id');
      final notesResult = await getAllNotes();
      
      final notes = notesResult.map(
        (existingNotes) => existingNotes,
        failed: (error) => throw Exception('Ошибка получения заметок: $error'),
      );

      // Удаляем заметку
      notes.removeWhere((note) => note.id == id);

      // Сохраняем обновленный список
      final notesJson = notes.map((note) => jsonEncode(note.toJson())).toList();
      await _sharedPreferences.setStringList(_notesKey, notesJson);
      debugPrint('BlocknoteRepository: удалено, осталось ${notes.length} заметок');
    });
  }

  @override
  Future<Result<List<Note>, Failure>> searchNotes(String query) {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: поиск заметок по запросу: $query');
      final notesResult = await getAllNotes();
      
      return notesResult.map(
        (notes) {
          final filteredNotes = notes.where((note) {
            final searchQuery = query.toLowerCase();
            return note.title.toLowerCase().contains(searchQuery) ||
                   note.content.toLowerCase().contains(searchQuery);
          }).toList();
          
          debugPrint('BlocknoteRepository: найдено ${filteredNotes.length} заметок по запросу');
          return filteredNotes;
        },
        failed: (error) => throw Exception('Ошибка поиска заметок: $error'),
      );
    });
  }

  @override
  Future<Result<void, Failure>> saveDraft(String noteId, DraftState draft) {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: сохраняем черновик для заметки: $noteId');
      final draftsJson = _sharedPreferences.getString(_draftsKey);
      final Map<String, dynamic> drafts = draftsJson != null
          ? jsonDecode(draftsJson) as Map<String, dynamic>
          : {};

      drafts[noteId] = {
        'title': draft.title,
        'content': draft.content,
      };

      await _sharedPreferences.setString(_draftsKey, jsonEncode(drafts));
      debugPrint('BlocknoteRepository: черновик сохранён');
    });
  }

  @override
  Future<Result<DraftState?, Failure>> loadDraft(String noteId) {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: загружаем черновик для заметки: $noteId');
      final draftsJson = _sharedPreferences.getString(_draftsKey);
      if (draftsJson == null) {
        debugPrint('BlocknoteRepository: черновики не найдены');
        return null;
      }

      final drafts = jsonDecode(draftsJson) as Map<String, dynamic>;
      final draftData = drafts[noteId] as Map<String, dynamic>?;
      
      if (draftData == null) {
        debugPrint('BlocknoteRepository: черновик для $noteId не найден');
        return null;
      }

      final draft = DraftState(
        title: draftData['title'] as String? ?? '',
        content: draftData['content'] as String? ?? '',
      );
      
      debugPrint('BlocknoteRepository: черновик загружен');
      return draft;
    });
  }

  @override
  Future<Result<void, Failure>> clearDraft(String noteId) {
    return makeCall(() async {
      debugPrint('BlocknoteRepository: очищаем черновик для заметки: $noteId');
      final draftsJson = _sharedPreferences.getString(_draftsKey);
      if (draftsJson == null) {
        return;
      }

      final drafts = jsonDecode(draftsJson) as Map<String, dynamic>;
      drafts.remove(noteId);

      await _sharedPreferences.setString(_draftsKey, jsonEncode(drafts));
      debugPrint('BlocknoteRepository: черновик очищен');
    });
  }
}
