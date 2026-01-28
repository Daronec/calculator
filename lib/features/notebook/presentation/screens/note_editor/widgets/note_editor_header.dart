import 'package:calc/features/notebook/presentation/models/note_editor_state.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/note_editor_wm.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// {@template note_editor_header.class}
/// Заголовок редактора заметок.
///
/// Отображает поле ввода заголовка с подсказкой.
/// {@endtemplate}
class NoteEditorHeader extends StatelessWidget {
  /// Состояние редактора
  final NoteEditorState state;

  /// WidgetModel для обновления заголовка
  final INoteEditorWM wm;

  /// {@macro note_editor_header.class}
  const NoteEditorHeader({
    super.key,
    required this.state,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    final colorScheme = AppColorScheme.of(context);

    // Адаптация для Field Mode
    final isFieldMode = wm.isFieldMode;
    final fontSize = isFieldMode ? 24.0 : 20.0;
    final padding = EdgeInsets.all(isFieldMode ? 20.0 : AppSizes.double16);

    return Padding(
      padding: padding,
      child: TextField(
        controller: wm.titleController,
        focusNode: wm.titleFocusNode,
        onChanged: wm.updateTitle,
        style: AppTextStyle.t20Bold.value.copyWith(
          color: colorScheme.black,
          fontSize: fontSize,
        ),
        decoration: InputDecoration(
          hintText: l10n.noteTitleHint,
          hintStyle: AppTextStyle.t20Bold.value.copyWith(
            color: colorScheme.gray,
            fontSize: fontSize,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

