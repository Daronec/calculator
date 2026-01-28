import '../quantity.dart';
import '../unit.dart';

/// {@template electrical_power_units.class}
/// Единицы измерения электрической мощности.
/// 
/// Базовая единица: Ватт (W).
/// {@endtemplate}
class ElectricalPowerUnits {
  /// Ватт (базовая единица)
  static const watt = Unit(
    id: 'w',
    symbol: 'Вт',
    quantity: Quantity.electricalPower,
    toBase: 1.0,
  );

  /// Киловатт
  static const kilowatt = Unit(
    id: 'kw',
    symbol: 'кВт',
    quantity: Quantity.electricalPower,
    toBase: 1000.0,
  );

  /// Мегаватт
  static const megawatt = Unit(
    id: 'mw',
    symbol: 'МВт',
    quantity: Quantity.electricalPower,
    toBase: 1000000.0,
  );

  /// Лошадиная сила
  static const horsepower = Unit(
    id: 'hp',
    symbol: 'л.с.',
    quantity: Quantity.electricalPower,
    toBase: 745.7,
  );

  /// BTU в час
  static const btuPerHour = Unit(
    id: 'btuh',
    symbol: 'BTU/ч',
    quantity: Quantity.electricalPower,
    toBase: 0.293071,
  );

  /// Все единицы электрической мощности
  static const all = [
    watt,
    kilowatt,
    megawatt,
    horsepower,
    btuPerHour,
  ];
}

