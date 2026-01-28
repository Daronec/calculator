import '../calculator_engine.dart';

/// Логгер для отладки расчётов
/// 
/// Используется только для диагностики и регрессий.
/// Легко отключается через `enabled = false`.
/// 
/// ❗ ПРАВИЛО: Логирование только в Engine, не в WM/UI
class CalculationLogger {
  /// Включено ли логирование
  /// 
  /// По умолчанию включено для debug-режима.
  /// Можно отключить в продакшене через `enabled = false`.
  /// 
  /// В продакшене можно также использовать:
  /// ```dart
  /// static bool enabled = !bool.fromEnvironment('dart.vm.product');
  /// ```
  static bool enabled = true;

  /// Логирование расчёта
  /// 
  /// Выводит информацию о входных данных и результате расчёта.
  /// 
  /// Формат лога:
  /// `[CALC][STATUS] type params={...} → result`
  static void log(
    CalculationInput input,
    CalculationResult result,
  ) {
    if (!enabled) return;

    final status = result.isSuccess ? 'SUCCESS' : 'ERROR';
    final payload = result.isSuccess
        ? 'valueSI=${result.valueSI}'
        : 'error=${result.error}';

    // ignore: avoid_print
    print('[CALC][$status] ${input.type} params=${input.params} → $payload');
  }
}
