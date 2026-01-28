import '../units/unit_value.dart';

/// {@template calculation_result.class}
/// Результат расчета калькулятора.
/// 
/// Содержит метку и значение с единицей измерения.
/// {@endtemplate}
class CalculationResult {
  /// Метка результата для отображения
  final String label;

  /// Значение с единицей измерения
  final UnitValue value;

  /// {@macro calculation_result.class}
  const CalculationResult({
    required this.label,
    required this.value,
  });
}

