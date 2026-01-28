import 'package:calc/features/notebook/presentation/screens/note_editor/note_editor_wm.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// {@template note_editor.class}
/// Редактор заметки с полями для заголовка и содержимого.
/// {@endtemplate}
class NoteEditor extends StatelessWidget {
  /// WidgetModel редактора заметок
  final INoteEditorWM wm;

  /// {@macro note_editor.class}
  const NoteEditor({
    super.key,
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
    final fontSize = isFieldMode ? 20.0 : 16.0;
    final lineHeight = isFieldMode ? 1.6 : 1.5;
    final padding = EdgeInsets.all(isFieldMode ? 20.0 : AppSizes.double16);

    // Используем GlobalKey из WM или создаём новый
    final fieldKey = wm.textFieldKey ?? GlobalKey();
    wm.textFieldKey ??= fieldKey;

    return ColoredBox(
      color: colorScheme.white,
      child: Column(
        children: [
          // Поле содержимого (заголовок уже отображается в NoteEditorHeader)
          Expanded(
            child: Padding(
              padding: padding,
              child: TextField(
                key: fieldKey,
                controller: wm.contentController,
                focusNode: wm.contentFocusNode,
                scrollController: wm.contentScrollController,
                onChanged: wm.updateContent,
                maxLines: null,
                expands: true,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                textAlignVertical: TextAlignVertical.top,
                style: AppTextStyle.t16.value.copyWith(
                  color: colorScheme.black,
                  fontSize: fontSize,
                  height: lineHeight,
                ),
                decoration: InputDecoration(
                  hintText: l10n.noteContentHint,
                  hintStyle: AppTextStyle.t16.value.copyWith(
                    color: colorScheme.gray,
                    fontSize: fontSize,
                    height: lineHeight,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
