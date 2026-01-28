import 'fan_curve.dart';

/// {@template fan.class}
/// Модель вентилятора.
/// 
/// Содержит только инженерные данные:
/// - характеристики
/// - кривые давления и мощности
/// - КПД
/// 
/// Никаких UI-полей.
/// {@endtemplate}
class Fan {
  /// Уникальный идентификатор вентилятора
  final String id;

  /// Производитель
  final String manufacturer;

  /// Модель
  final String model;

  /// Кривая давления (ΔP = f(Q))
  final FanCurve pressureCurve;

  /// Кривая мощности (P = f(Q))
  final FanCurve powerCurve;

  /// Максимальный КПД
  final double maxEfficiency;

  /// {@macro fan.class}
  const Fan({
    required this.id,
    required this.manufacturer,
    required this.model,
    required this.pressureCurve,
    required this.powerCurve,
    required this.maxEfficiency,
  });
}

