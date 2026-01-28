import 'package:calc/core/domain/entities/calculation_history_item.dart';
import 'package:calc/features/calculator/domain/repositories/i_calculation_history_repository.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/foundation.dart';

/// {@template history_model.class}
/// [ElementaryModel] для [HistoryScreen].
/// {@endtemplate}
final class HistoryModel extends ElementaryModel {
  final ICalculationHistoryRepository _calculationHistoryRepository;

  /// {@macro history_model.class}
  HistoryModel({
    required ICalculationHistoryRepository calculationHistoryRepository,
    super.errorHandler,
  }) : _calculationHistoryRepository = calculationHistoryRepository;

  /// Получить историю вычислений.
  Future<List<CalculationHistoryItem>> getHistory() async {
    debugPrint('HistoryModel: запрашиваем историю из репозитория');
    final result = await _calculationHistoryRepository.getHistory();
    return result.map(
      (history) {
        debugPrint('HistoryModel: получено ${history.length} записей');
        return history;
      },
      failed: (error) {
        debugPrint('HistoryModel: ошибка получения истории: $error');
        return <CalculationHistoryItem>[];
      },
    );
  }

  /// Очистить историю.
  Future<void> clearHistory() async {
    final result = await _calculationHistoryRepository.clearHistory();
    result.when(
      (data) => debugPrint('История очищена'),
      error: (error) => debugPrint('Ошибка очистки истории: $error'),
    );
  }

  /// Удалить элемент из истории.
  Future<void> removeFromHistory(String id) async {
    final result = await _calculationHistoryRepository.removeFromHistory(id);
    result.when(
      (data) => debugPrint('Элемент удален из истории'),
      error: (error) => debugPrint('Ошибка удаления элемента: $error'),
    );
  }
}
