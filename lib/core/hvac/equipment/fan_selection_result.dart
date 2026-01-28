import 'fan.dart';

/// {@template fan_selection_result.class}
/// Результат подбора вентилятора.
/// 
/// Содержит:
/// - вентилятор
/// - рабочее давление на кривой
/// - мощность
/// - подходит ли вентилятор
/// {@endtemplate}
class FanSelectionResult {
  /// Вентилятор
  final Fan fan;

  /// Рабочее давление на кривой вентилятора (Па)
  final double workingPressure;

  /// Мощность при рабочей точке (кВт)
  final double power;

  /// Подходит ли вентилятор (давление >= требуемого)
  final bool fits;

  /// {@macro fan_selection_result.class}
  const FanSelectionResult({
    required this.fan,
    required this.workingPressure,
    required this.power,
    required this.fits,
  });
}

