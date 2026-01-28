import 'system_curve.dart';

/// {@template system_curve_calculator.class}
/// Калькулятор для работы с кривой системы.
/// 
/// Позволяет получить кривую системы из точки расчёта сети.
/// {@endtemplate}
class SystemCurveCalculator {
  /// Создать кривую системы из точки
  /// 
  /// Используется для построения кривой системы на основе
  /// результатов расчёта сети воздуховодов.
  /// 
  /// Формула: K = ΔP / Q²
  static SystemCurve fromPoint({
    required double flow, // м³/с
    required double pressure, // Па
  }) {
    if (flow <= 0) {
      throw ArgumentError('Flow must be positive');
    }

    final k = pressure / (flow * flow);
    return SystemCurve(k: k);
  }
}

