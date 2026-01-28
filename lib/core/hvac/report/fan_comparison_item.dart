import '../equipment/fan.dart';

/// {@template fan_comparison_item.class}
/// Элемент сравнения вентиляторов в отчёте.
/// 
/// Содержит данные о вентиляторе и его параметрах для таблицы сравнения.
/// {@endtemplate}
class FanComparisonItem {
  /// Вентилятор
  final Fan fan;

  /// Рабочее давление (Па)
  final double workingPressure;

  /// Мощность (кВт)
  final double power;

  /// Подходит ли вентилятор
  final bool fits;

  /// Запас по давлению (%)
  final double? pressureReserve;

  /// {@macro fan_comparison_item.class}
  const FanComparisonItem({
    required this.fan,
    required this.workingPressure,
    required this.power,
    required this.fits,
    this.pressureReserve,
  });
}

