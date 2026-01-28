import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/notebook_wm.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/widgets/notebook_note_card.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:flutter/material.dart';

/// {@template notebook_notes_list.class}
/// Список заметок в блокноте.
/// {@endtemplate}
class NotebookNotesList extends StatelessWidget {
  /// WidgetModel блокнота
  final INotebookWM wm;

  /// {@macro notebook_notes_list.class}
  const NotebookNotesList({
    super.key,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Note>>(
      valueListenable: wm.notes,
      builder: (context, notes, child) {
        if (notes.isEmpty) {
          return const NotebookEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return NotebookNoteCard(
              note: note,
              wm: wm,
            );
          },
        );
      },
    );
  }
}

/// {@template notebook_empty_state.class}
/// Пустое состояние блокнота.
/// {@endtemplate}
class NotebookEmptyState extends StatelessWidget {
  /// {@macro notebook_empty_state.class}
  const NotebookEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.note_add,
            size: 64,
            color: Colors.grey,
          ),
          const Height(16),
          Text(
            l10n.noNotes,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const Height(8),
          Text(
            l10n.createFirstNoteHint,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
