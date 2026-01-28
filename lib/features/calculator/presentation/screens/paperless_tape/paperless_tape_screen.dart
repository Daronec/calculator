import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/features/calculator/presentation/screens/paperless_tape/paperless_tape_wm.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

/// {@template paperless_tape_screen.class}
/// PaperlessTapeScreen - экран ленты операций (Paperless Tape).
/// Отображает историю последних 30 операций в формате ленты.
/// {@endtemplate}
@RoutePage()
class PaperlessTapeScreen extends BaseWidget<IPaperlessTapeWM> {
  /// {@macro paperless_tape_screen.class}
  PaperlessTapeScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultPaperlessTapeWMFactory,
  }) : super(wmFactory);

  @override
  Widget buildDesktop(IPaperlessTapeWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(IPaperlessTapeWM wm) {
    final l10n = wm.l10n;
    return Builder(
      builder: (context) => SafeArea(
        child: Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: AppBar(
            title: Text(
              l10n.paperlessTapeTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.deepPurple[800],
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_sweep, color: Colors.white),
                onPressed: () => _showClearDialog(context, wm),
              ),
            ],
          ),
          body: ValueListenableBuilder<List<String>>(
            valueListenable: wm.entries,
            builder: (context, entries, child) {
              if (entries.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.receipt_long,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const Height(16),
                      Text(
                        l10n.tapeEmpty,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      const Height(8),
                      Text(
                        l10n.tapeEmptyHint,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return _TapeEntryWidget(
                    entry: entry,
                    index: index + 1,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showClearDialog(BuildContext context, IPaperlessTapeWM wm) {
    final l10n = wm.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clearTapeTitle),
        content: Text(l10n.clearTapeMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              wm.clearTape();
              Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.clearTapeConfirm),
          ),
        ],
      ),
    );
  }
}

/// Виджет для отображения одной записи ленты
class _TapeEntryWidget extends StatelessWidget {
  final String entry;
  final int index;

  const _TapeEntryWidget({
    required this.entry,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Номер записи
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.deepPurple[100],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '$index',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple[800],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Текст записи
          Expanded(
            child: Text(
              entry,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
