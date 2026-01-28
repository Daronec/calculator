import 'package:auto_route/auto_route.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/core/domain/entities/calculation_history_item.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:calc/features/calculator/presentation/screens/history/history_model.dart';
import 'package:calc/features/calculator/presentation/screens/history/history_screen.dart';
import 'package:calc/uikit/dialogs/app_dialog.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// DI factory for [HistoryWM].
HistoryWM defaultHistoryWMFactory(BuildContext context) {
  final scope = context.read<ICalculatorScope>();
  final snackController = SnackQueueProvider.of(context);
  return HistoryWM(
    HistoryModel(calculationHistoryRepository: scope.calculationHistoryRepository),
    snackController: snackController,
  );
}

/// Interface for [HistoryWM].
abstract interface class IHistoryWM implements IBaseWidgetModel {
  /// История вычислений.
  ValueNotifier<List<CalculationHistoryItem>> get history;

  /// Загрузить историю.
  Future<void> loadHistory();

  /// Очистить всю историю.
  Future<void> clearHistory();

  /// Удалить элемент из истории.
  Future<void> deleteItem(CalculationHistoryItem item);

  /// Использовать элемент истории.
  void useHistoryItem(CalculationHistoryItem item);

  /// Назад к калькулятору.
  void onBackPressed();

  /// Закрыть диалог
  void closeDialog();

  /// Подтвердить очистку истории
  void confirmClearHistory();

  /// Подтвердить удаление элемента
  void confirmDeleteItem(CalculationHistoryItem item);

  /// Очистить историю.
  void onClearHistoryPressed();

  /// Нажатие на элемент истории.
  void onHistoryItemPressed(CalculationHistoryItem item);

  /// Удалить элемент истории.
  void onDeleteItemPressed(CalculationHistoryItem item);

  /// Форматировать дату и время для отображения.
  String formatDateTime(DateTime dateTime);
}

/// {@template history_wm.class}
/// [WidgetModel] for [HistoryScreen].
/// {@endtemplate}
final class HistoryWM
    extends BaseWidgetModel<HistoryScreen, HistoryModel>
    implements IHistoryWM {
  
  @override
  late final ValueNotifier<List<CalculationHistoryItem>> history = 
      ValueNotifier<List<CalculationHistoryItem>>([]);

  /// {@macro history_wm.class}
  HistoryWM(super._model, {required super.snackController});

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    // Загружаем историю при инициализации
    loadHistory();
  }

  @override
  Future<void> loadHistory() async {
    debugPrint('Загружаем историю...');
    final result = await model.getHistory();
    debugPrint('Загружено записей: ${result.length}');
    history.value = result;
  }

  @override
  Future<void> clearHistory() async {
    await model.clearHistory();
    history.value = [];
  }

  @override
  Future<void> deleteItem(CalculationHistoryItem item) async {
    await model.removeFromHistory(item.id);
    // Обновляем список
    final currentHistory = history.value;
    history.value = currentHistory.where((h) => h.id != item.id).toList();
  }

  @override
  void useHistoryItem(CalculationHistoryItem item) {
    // TODO: Передать элемент обратно в калькулятор
    debugPrint('Использовать элемент истории: ${item.expression} = ${item.result}');
    // Здесь можно было бы передать данные обратно в калькулятор,
    // но пока просто логируем
  }

  @override
  void onBackPressed() {
    context.router.maybePop();
  }

  @override
  void onClearHistoryPressed() {
    showAppDialog(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.clearHistoryTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(l10n.clearHistoryMessage),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: closeDialog,
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: confirmClearHistory,
                child: Text(l10n.clearHistoryConfirm, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void onHistoryItemPressed(CalculationHistoryItem item) {
    useHistoryItem(item);
    context.router.maybePop(); // Возвращаемся к калькулятору
  }

  @override
  void onDeleteItemPressed(CalculationHistoryItem item) {
    showAppDialog(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.deleteItemTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(l10n.deleteItemMessage(item.expression, item.result)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: closeDialog,
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => confirmDeleteItem(item),
                child: Text(l10n.deleteItemConfirm, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} дн. назад';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ч. назад';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} мин. назад';
    } else {
      return 'Только что';
    }
  }

  @override
  void closeDialog() {
    debugPrint('HistoryWM: закрываем диалог');
    Navigator.of(context).pop();
  }

  @override
  void confirmClearHistory() {
    debugPrint('HistoryWM: подтверждаем очистку истории');
    Navigator.of(context).pop();
    clearHistory();
  }

  @override
  void confirmDeleteItem(CalculationHistoryItem item) {
    debugPrint('HistoryWM: подтверждаем удаление элемента: ${item.expression}');
    Navigator.of(context).pop();
    deleteItem(item);
  }

  @override
  void dispose() {
    history.dispose();
    super.dispose();
  }
}
