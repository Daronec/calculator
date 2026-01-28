import 'package:calc/core/domain/entities/calculation_history_item.dart';
import 'package:calc/features/calculator/presentation/screens/history/history_wm.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:calc/uikit/layout_helpers/width.dart';
import 'package:flutter/material.dart';

/// {@template history_item_widget.class}
/// Виджет для отображения элемента истории вычислений.
/// {@endtemplate}
class HistoryItemWidget extends StatelessWidget {
  /// Элемент истории.
  final CalculationHistoryItem item;

  /// WidgetModel для обработки действий.
  final IHistoryWM wm;

  /// {@macro history_item_widget.class}
  const HistoryItemWidget({
    super.key,
    required this.item,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => wm.onHistoryItemPressed(item),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Выражение
              Text(
                item.expression,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const Height(8),
              // Результат
              Text(
                '= ${item.result}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const Height(8),
              // Время
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const Width(4),
                  Text(
                    wm.formatDateTime(item.timestamp),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const Spacer(),
                  // Кнопка удаления
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 20,
                    ),
                    onPressed: () => wm.onDeleteItemPressed(item),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
