import 'package:auto_route/auto_route.dart';
import 'package:calc/features/notebook/domain/entities/note_input_source.dart';
import 'package:calc/features/notebook/domain/entities/note_status.dart';
import 'package:calc/features/notebook/domain/entities/note_type.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/note_editor_wm.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/widgets/note_editor_body.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/widgets/note_editor_export_menu.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/widgets/note_editor_header.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/others/app_divider.dart';
import 'package:calc/uikit/scaffold/app_scaffold.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

/// {@template note_editor_screen.class}
/// NoteEditorScreen - полноэкранный редактор заметок.
/// {@endtemplate}
@RoutePage()
class NoteEditorScreen extends ElementaryWidget<INoteEditorWM> {
  /// ID заметки для редактирования (null для новой заметки)
  final String? noteId;

  /// Тип заметки (обязателен для новой заметки)
  final NoteType? type;

  /// Контекстный ключ
  final String? contextKey;

  /// Источник ввода
  final NoteInputSource source;

  /// Принудительное редактирование (для decision)
  final bool forceEdit;

  /// Callback для обновления списка заметок после сохранения
  final VoidCallback? onNoteSaved;

  /// {@macro note_editor_screen.class}
  NoteEditorScreen({
    super.key,
    this.noteId,
    this.type,
    this.contextKey,
    this.source = NoteInputSource.manual,
    this.forceEdit = false,
    this.onNoteSaved,
  }) : super(defaultNoteEditorWMFactory) {
    debugPrint(
      'NoteEditorScreen: конструктор вызван (noteId: $noteId, type: $type)',
    );
  }

  @override
  Widget build(INoteEditorWM wm) {
    debugPrint('NoteEditorScreen: build() вызван');
    // Устанавливаем заметку в WidgetModel при первом построении
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('NoteEditorScreen: addPostFrameCallback выполнен');
      if (noteId != null) {
        // Загружаем заметку по ID
        wm.loadNoteById(noteId!);
      } else {
        // Новая заметка
        wm.setNote(null);
      }
      wm.setEditorParams(type: type, source: source, contextKey: contextKey);
      wm.setForceEdit(forceEdit);
      if (onNoteSaved != null) {
        wm.setOnNoteSaved(onNoteSaved!);
      }
    });

    return Builder(
      builder: (context) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            final shouldPop = await wm.onTryClose();
            if (shouldPop && context.mounted) {
              context.router.maybePop();
            }
          },
          child: AppScaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => context.router.maybePop()),
              title: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  if (l10n == null) {
                    throw FlutterError('AppLocalizations not found in context');
                  }
                  return ValueListenableBuilder<String>(
                    valueListenable: wm.title,
                    builder: (context, title, child) {
                      final note = wm.note;
                      final isDraft =
                          note != null && note.status == NoteStatus.draft;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(noteId == null ? l10n.newNote : l10n.editNote),
                          if (isDraft)
                            Text(
                              l10n.draft,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.orange,
                                    fontSize: 12,
                                  ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
              actions: [
                ValueListenableBuilder<String>(
                  valueListenable: wm.title,
                  builder: (context, titleValue, child) {
                    final canSaveNow = wm.canSave;
                    return IconButton(
                      onPressed: canSaveNow ? wm.saveNote : null,
                      icon: Icon(
                        Icons.save,
                        color: canSaveNow ? Colors.blue : Colors.grey,
                      ),
                    );
                  },
                ),
                // Переключатель Field Mode
                // IconButton(
                //   icon: Icon(
                //     wm.isFieldMode ? Icons.visibility : Icons.visibility_off,
                //   ),
                //   tooltip: wm.isFieldMode ? 'Обычный режим' : 'Полевой режим',
                //   onPressed: wm.toggleFieldMode,
                // ),
                NoteEditorExportMenu(wm: wm),
              ],
            ),
            body: Column(
              children: [
                // Заголовок
                NoteEditorHeader(state: wm.state, wm: wm),
                const AppDivider(height: AppSizes.double1),
                // Тело редактора
                NoteEditorBody(state: wm.state, wm: wm),
                // Footer с кнопками (скрыт в Field Mode)
                if (!wm.isFieldMode) _NoteEditorFooter(wm: wm),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Футер редактора с кнопками действий
class _NoteEditorFooter extends StatelessWidget {
  final INoteEditorWM wm;

  const _NoteEditorFooter({required this.wm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }

    // Voice input intentionally removed.
    // Reasons:
    // - Huawei devices without GMS
    // - APK size constraints
    // - Runtime download not allowed
    // Decision: product does NOT support voice input.
    return const SizedBox.shrink();
  }
}
