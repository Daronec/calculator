import 'package:calc/features/notebook/presentation/screens/note_editor/note_editor_wm.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Действия экспорта заметки
enum NoteExportAction {
  /// Экспорт в Markdown
  md,
  
  /// Экспорт в PDF
  pdf,
}

/// {@template note_editor_export_menu.class}
/// Меню экспорта заметки.
/// 
/// Отображает PopupMenuButton с опциями экспорта (Markdown, PDF).
/// {@endtemplate}
class NoteEditorExportMenu extends StatelessWidget {
  /// WidgetModel редактора заметок
  final INoteEditorWM wm;

  /// {@macro note_editor_export_menu.class}
  const NoteEditorExportMenu({
    super.key,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }

    return PopupMenuButton<NoteExportAction>(
      icon: const Icon(Icons.more_vert),
      tooltip: l10n.export,
      onSelected: (action) {
        switch (action) {
          case NoteExportAction.md:
            wm.exportMarkdown();
            break;
          case NoteExportAction.pdf:
            wm.exportPdf();
            break;
        }
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem(
            value: NoteExportAction.md,
            child: Row(
              children: [
                const Icon(Icons.description),
                const SizedBox(width: 8),
                Text(l10n.exportAsMarkdown),
              ],
            ),
          ),
          PopupMenuItem(
            value: NoteExportAction.pdf,
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf),
                const SizedBox(width: 8),
                Text(l10n.exportAsPdf),
              ],
            ),
          ),
        ];
      },
    );
  }
}
