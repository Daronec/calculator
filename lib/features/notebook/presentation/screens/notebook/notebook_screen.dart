import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/features/notebook/domain/app_mode.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/widgets/notebook_notes_list.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/widgets/notebook_search_bar.dart';
// Voice input intentionally removed.
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import 'notebook_wm.dart';

/// {@template notebook_screen.class}
/// NotebookScreen - экран блокнота.
/// {@endtemplate}
@RoutePage()
class NotebookScreen extends BaseWidget<INotebookWM> {
  /// {@macro notebook_screen.class}
  const NotebookScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultNotebookWMFactory,
  }) : super(wmFactory);

  @override
  Widget buildDesktop(INotebookWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(INotebookWM wm) {
    final l10n = wm.l10n;
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(
            l10n.notebookTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.deepPurple[800],
          elevation: 0,
          automaticallyImplyLeading: false,
          actions: [
            // Кнопка экспорта в PDF (всегда видна)
            IconButton(
              icon: const Icon(Icons.share, color: Colors.white),
              onPressed: wm.exportJournalToPdf,
              tooltip: 'Экспортировать журнал в PDF',
            ),
            // Кнопка настроек единиц измерения (скрыта в Field Mode)
            if (wm.appMode != AppMode.field)
              IconButton(
                icon: const Icon(Icons.straighten, color: Colors.white),
                onPressed: wm.openMeasurementSettings,
                tooltip: l10n.measurementSettingsTooltip,
              ),
            // Кнопка создания заметки (скрыта в Field Mode, там используется микрофон)
            if (wm.appMode != AppMode.field)
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: wm.createNote,
                tooltip: l10n.createNoteTooltip,
              ),
          ],
        ),
        body: Column(
          children: [
            // Поиск (скрыт в Field Mode)
            if (wm.appMode != AppMode.field) NotebookSearchBar(wm: wm),
            // Список заметок
            Expanded(
              child: NotebookNotesList(wm: wm),
            ),
            // Voice input intentionally removed.
            // Reasons:
            // - Huawei devices without GMS
            // - APK size constraints
            // - Runtime download not allowed
            // Decision: product does NOT support voice input.
          ],
        ),
      ),
    );
  }
}