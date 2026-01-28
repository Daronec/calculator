import 'package:calc/features/notebook/presentation/models/note_editor_state.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/note_editor_wm.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/widgets/note_editor.dart';
import 'package:flutter/material.dart';

/// {@template note_editor_body.class}
/// Тело редактора заметок.
///
/// Простой текстовый редактор без markdown-функций.
/// {@endtemplate}
class NoteEditorBody extends StatelessWidget {
  /// Состояние редактора
  final NoteEditorState state;

  /// WidgetModel для доступа к контроллерам и методам
  final INoteEditorWM wm;

  /// {@macro note_editor_body.class}
  const NoteEditorBody({
    super.key,
    required this.state,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NoteEditor(
        wm: wm,
      ),
    );
  }
}

