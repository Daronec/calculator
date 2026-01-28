/// {@template note_editor_state.class}
/// Состояние редактора заметок.
///
/// Инкапсулирует все изменяемое состояние редактора:
/// - заголовок заметки
/// - содержимое заметки
/// {@endtemplate}
class NoteEditorState {
  /// Заголовок заметки
  final String title;

  /// Содержимое заметки
  final String content;

  /// {@macro note_editor_state.class}
  const NoteEditorState({
    required this.title,
    required this.content,
  });

  /// Создать начальное состояние
  factory NoteEditorState.initial() {
    return const NoteEditorState(
      title: '',
      content: '',
    );
  }

  /// Создать копию состояния с обновленными полями
  NoteEditorState copyWith({
    String? title,
    String? content,
  }) {
    return NoteEditorState(
      title: title ?? this.title,
      content: content ?? this.content,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteEditorState &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          content == other.content;

  @override
  int get hashCode => title.hashCode ^ content.hashCode;
}
