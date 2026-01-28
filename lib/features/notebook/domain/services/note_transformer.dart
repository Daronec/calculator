import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/domain/entities/note_type.dart';

/// Сервис для преобразования типов заметок.
/// 
/// Позволяет преобразовывать заметки из черновиков (todo/question) в решения (decision/constraint).
/// Все преобразования явные, требуют подтверждения пользователя.
class NoteTransformer {
  /// Преобразовать заметку в decision.
  /// 
  /// Правила:
  /// - Можно преобразовать из todo, question, constraint
  /// - Заметка становится read-only
  /// - Обновляется updatedAt
  /// 
  /// [note] - заметка для преобразования
  /// [additionalContent] - дополнительный текст (опционально, для объяснения решения)
  static Note transformToDecision({
    required Note note,
    String? additionalContent,
  }) {
    if (note.type == NoteType.decision) {
      throw ArgumentError('Note is already a decision');
    }

    // Объединяем содержимое, если есть дополнительный текст
    final finalContent = additionalContent != null && additionalContent.isNotEmpty
        ? '${note.content}\n\n---\n\n$additionalContent'
        : note.content;

    return note.copyWith(
      type: NoteType.decision,
      content: finalContent,
      updatedAt: DateTime.now(),
    );
  }

  /// Преобразовать заметку в constraint.
  /// 
  /// Правила:
  /// - Можно преобразовать из todo, question
  /// - Требуется contextKey (если его нет, используется текущий)
  /// - Обновляется updatedAt
  /// 
  /// [note] - заметка для преобразования
  /// [contextKey] - контекстный ключ (обязателен для constraint)
  static Note transformToConstraint({
    required Note note,
    required String contextKey,
  }) {
    if (note.type == NoteType.constraint) {
      throw ArgumentError('Note is already a constraint');
    }

    if (contextKey.trim().isEmpty) {
      throw ArgumentError('Context key is required for constraint');
    }

    return note.copyWith(
      type: NoteType.constraint,
      contextKey: contextKey,
      updatedAt: DateTime.now(),
    );
  }

  /// Проверить, можно ли преобразовать заметку в decision.
  /// 
  /// Decision можно создать из todo, question, constraint.
  /// Нельзя из ux.
  static bool canTransformToDecision(Note note) {
    return note.type != NoteType.decision && note.type != NoteType.ux;
  }

  /// Проверить, можно ли преобразовать заметку в constraint.
  /// 
  /// Constraint можно создать из todo, question.
  static bool canTransformToConstraint(Note note) {
    return note.type == NoteType.todo || note.type == NoteType.question;
  }

  /// Получить список доступных типов для преобразования.
  /// 
  /// Возвращает список типов, в которые можно преобразовать данную заметку.
  static List<NoteType> getAvailableTransformations(Note note) {
    final available = <NoteType>[];

    if (canTransformToDecision(note)) {
      available.add(NoteType.decision);
    }

    if (canTransformToConstraint(note)) {
      available.add(NoteType.constraint);
    }

    return available;
  }
}

