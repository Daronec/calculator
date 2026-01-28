import '../calculator_engine.dart';

/// Execution Layer для выполнения расчетов
/// 
/// Это единственное место, где вызывается engine.calculate().
/// WM эмитит Effect.CALCULATE, Execution Layer выполняет его.
/// 
/// См. contracts/wm_engine_causal.yaml для полного описания контракта.
class CalculationExecutor {
  final CalculatorEngine engine;

  CalculationExecutor(this.engine);

  /// Выполнить расчет
  /// 
  /// Это единственный способ вызвать engine.calculate().
  /// Все вызовы Engine должны идти через этот метод.
  /// 
  /// [input] - входные данные для расчета
  /// 
  /// Возвращает результат расчета.
  CalculationResult execute(CalculationInput input) {
    return engine.calculate(input);
  }
}

