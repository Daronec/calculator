import 'dart:convert';
import 'package:calc/core/architecture/data/repository/base_repository.dart';
import 'package:calc/core/architecture/domain/entity/result.dart';
import 'package:calc/core/architecture/domain/entity/failure.dart';
import 'package:calc/core/domain/entities/calculation_history_item.dart';
import 'package:calc/features/calculator/domain/repositories/i_calculation_history_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Реализация репозитория истории вычислений.
class CalculationHistoryRepositoryImpl extends BaseRepository 
    implements ICalculationHistoryRepository {
  
  final SharedPreferences _sharedPreferences;
  static const String _historyKey = 'calculator_history';

  /// Конструктор.
  CalculationHistoryRepositoryImpl(
    this._sharedPreferences, {
    required super.logWriter,
  });

  @override
  Future<Result<List<CalculationHistoryItem>, Failure>> getHistory() {
    return makeCall(() async {
      debugPrint('CalculationHistoryRepositoryImpl: получаем историю из SharedPreferences');
      final historyJson = _sharedPreferences.getStringList(_historyKey) ?? [];
      debugPrint('CalculationHistoryRepositoryImpl: найдено ${historyJson.length} JSON записей');
      
      final history = historyJson
          .map((json) => CalculationHistoryItem.fromJson(jsonDecode(json)))
          .toList();
      
      // Сортируем по времени (новые сверху)
      history.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      debugPrint('CalculationHistoryRepositoryImpl: возвращаем ${history.length} записей');
      return history;
    });
  }

  @override
  Future<Result<void, Failure>> addToHistory(CalculationHistoryItem item) {
    return makeCall(() async {
      debugPrint('CalculationHistoryRepositoryImpl: добавляем в историю: ${item.expression} = ${item.result}');
      final historyJson = _sharedPreferences.getStringList(_historyKey) ?? [];
      debugPrint('CalculationHistoryRepositoryImpl: текущее количество записей: ${historyJson.length}');
      
      // Добавляем новый элемент в начало
      historyJson.insert(0, jsonEncode(item.toJson()));
      
      // Ограничиваем историю 100 элементами
      if (historyJson.length > 100) {
        historyJson.removeRange(100, historyJson.length);
      }
      
      await _sharedPreferences.setStringList(_historyKey, historyJson);
      debugPrint('CalculationHistoryRepositoryImpl: сохранено ${historyJson.length} записей в SharedPreferences');
    });
  }

  @override
  Future<Result<void, Failure>> clearHistory() {
    return makeCall(() async {
      await _sharedPreferences.remove(_historyKey);
    });
  }

  @override
  Future<Result<void, Failure>> removeFromHistory(String id) {
    return makeCall(() async {
      final historyJson = _sharedPreferences.getStringList(_historyKey) ?? [];
      historyJson.removeWhere((json) {
        final item = CalculationHistoryItem.fromJson(jsonDecode(json));
        return item.id == id;
      });
      await _sharedPreferences.setStringList(_historyKey, historyJson);
    });
  }

  @override
  Future<Result<List<CalculationHistoryItem>, Failure>> getRecentHistory(int count) {
    return makeCall(() async {
      final historyResult = await getHistory();
      return historyResult.map(
        (history) => history.take(count).toList(),
        failed: (error) => throw Exception('Ошибка получения истории: $error'),
      );
    });
  }
}
