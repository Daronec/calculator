import 'package:calc/features/notebook/domain/entities/note.dart';

/// {@template draft_state.class}
/// Состояние черновика заметки.
///
/// Отдельная версия заметки, которая редактируется пользователем.
/// Отличается от сохранённой версии (Note) и может быть восстановлена.
/// {@endtemplate}
class DraftState {
  /// Заголовок заметки
  final String title;

  /// Содержимое заметки
  final String content;

  /// {@macro draft_state.class}
  const DraftState({
    required this.title,
    required this.content,
  });

  /// Создать черновик из заметки
  factory DraftState.fromNote(Note note) {
    return DraftState(
      title: note.title,
      content: note.content,
    );
  }

  /// Создать пустой черновик
  factory DraftState.empty() {
    return const DraftState(
      title: '',
      content: '',
    );
  }

  /// Создать копию с обновленными полями
  DraftState copyWith({
    String? title,
    String? content,
  }) {
    return DraftState(
      title: title ?? this.title,
      content: content ?? this.content,
    );
  }

  /// Проверить, равен ли черновик заметке
  bool equals(Note note) {
    return title == note.title && content == note.content;
  }

  /// Проверить, пуст ли черновик
  bool get isEmpty => title.trim().isEmpty && content.trim().isEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DraftState &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          content == other.content;

  @override
  int get hashCode => title.hashCode ^ content.hashCode;
}
