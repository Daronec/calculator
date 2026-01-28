import 'package:calc/features/notebook/presentation/screens/notebook/notebook_wm.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template notebook_search_bar.class}
/// Панель поиска заметок.
/// {@endtemplate}
class NotebookSearchBar extends StatelessWidget {
  /// WidgetModel блокнота
  final INotebookWM wm;

  /// {@macro notebook_search_bar.class}
  const NotebookSearchBar({
    super.key,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: TextField(
        onChanged: wm.searchNotes,
        decoration: InputDecoration(
          hintText: l10n?.searchNotesHint ?? 'Поиск заметок...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
      ),
    );
  }
}
