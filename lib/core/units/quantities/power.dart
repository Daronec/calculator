import '../quantity.dart';
import '../unit.dart';

/// {@template power_units.class}
/// Единицы измерения механической мощности.
/// 
/// Базовая единица: Ватт (W).
/// {@endtemplate}
class PowerUnits {
  /// Ватт (базовая единица)
  static const watt = Unit(
    id: 'w',
    symbol: 'Вт',
    quantity: Quantity.mechanicalPower,
    toBase: 1.0,
  );

  /// Киловатт
  static const kilowatt = Unit(
    id: 'kw',
    symbol: 'кВт',
    quantity: Quantity.mechanicalPower,
    toBase: 1000.0,
  );

  /// Лошадиная сила
  static const horsepower = Unit(
    id: 'hp',
    symbol: 'л.с.',
    quantity: Quantity.mechanicalPower,
    toBase: 745.7,
  );

  /// Лошадиная сила (метрическая)
  static const metricHorsepower = Unit(
    id: 'hp_metric',
    symbol: 'л.с. (метр.)',
    quantity: Quantity.mechanicalPower,
    toBase: 735.499,
  );

  /// Фут-фунт в секунду
  static const footPoundPerSecond = Unit(
    id: 'ft_lb_s',
    symbol: 'фут-фунт/сек',
    quantity: Quantity.mechanicalPower,
    toBase: 1.35582,
  );

  /// Все единицы механической мощности
  static const all = [
    watt,
    kilowatt,
    horsepower,
    metricHorsepower,
    footPoundPerSecond,
  ];
}

