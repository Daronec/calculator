import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/notebook_wm.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/widgets/notebook_delete_dialog.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/dialogs/app_dialog.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:calc/uikit/layout_helpers/width.dart';
import 'package:flutter/material.dart';

/// {@template notebook_note_card.class}
/// Карточка заметки в блокноте.
/// {@endtemplate}
class NotebookNoteCard extends StatelessWidget {
  /// Заметка для отображения
  final Note note;

  /// WidgetModel блокнота
  final INotebookWM wm;

  /// {@macro notebook_note_card.class}
  const NotebookNoteCard({
    super.key,
    required this.note,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          onTap: () => wm.editNote(note),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Заголовок
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          _showDeleteDialog(context);
                        }
                      },
                      itemBuilder: (context) {
                        final l10n = AppLocalizations.of(context);
                        return [
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(Icons.delete, color: Colors.red),
                                const Width(8),
                                Text(l10n?.delete ?? 'Удалить'),
                              ],
                            ),
                          ),
                        ];
                      },
                    ),
                  ],
                ),
                const Height(8),
                // Содержимое
                Builder(
                  builder: (context) {
                    final l10n = AppLocalizations.of(context);
                    return Text(
                      note.content.isEmpty ? (l10n?.emptyNote ?? 'Пустая заметка') : note.content,
                      style: TextStyle(
                        fontSize: 14,
                        color: note.content.isEmpty ? Colors.grey : Colors.black87,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    );
                  },
                ),
                const Height(8),
                // Время обновления
                Text(
                  wm.formatDateTime(note.updatedAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Показывает диалог подтверждения удаления
  Future<void> _showDeleteDialog(BuildContext context) async {
    final confirmed = await showAppDialog<bool>(
      context,
      NotebookDeleteDialog(
        note: note,
      ),
      dialogSize: Size(340, 240),
    );
    
    if (confirmed == true && context.mounted) {
      await wm.deleteNote(note);
    }
  }
}
