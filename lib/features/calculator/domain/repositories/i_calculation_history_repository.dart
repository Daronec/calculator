import 'package:calc/core/architecture/domain/entity/result.dart';
import 'package:calc/core/architecture/domain/entity/failure.dart';
import 'package:calc/core/domain/entities/calculation_history_item.dart';

/// Репозиторий для истории вычислений калькулятора.
abstract interface class ICalculationHistoryRepository {
  /// Получить всю историю вычислений.
  Future<Result<List<CalculationHistoryItem>, Failure>> getHistory();

  /// Добавить элемент в историю.
  Future<Result<void, Failure>> addToHistory(CalculationHistoryItem item);

  /// Очистить всю историю.
  Future<Result<void, Failure>> clearHistory();

  /// Удалить элемент из истории по ID.
  Future<Result<void, Failure>> removeFromHistory(String id);

  /// Получить последние N элементов истории.
  Future<Result<List<CalculationHistoryItem>, Failure>> getRecentHistory(int count);
}
