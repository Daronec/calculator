import '../quantity.dart';
import '../unit.dart';

/// {@template electrical_current_units.class}
/// Единицы измерения электрического тока.
/// 
/// Базовая единица: Ампер (A).
/// {@endtemplate}
class ElectricalCurrentUnits {
  /// Ампер (базовая единица)
  static const ampere = Unit(
    id: 'a',
    symbol: 'А',
    quantity: Quantity.electricalCurrent,
    toBase: 1.0,
  );

  /// Миллиампер
  static const milliampere = Unit(
    id: 'ma',
    symbol: 'мА',
    quantity: Quantity.electricalCurrent,
    toBase: 0.001,
  );

  /// Килоампер
  static const kiloampere = Unit(
    id: 'ka',
    symbol: 'кА',
    quantity: Quantity.electricalCurrent,
    toBase: 1000.0,
  );

  /// Все единицы электрического тока
  static const all = [
    milliampere,
    ampere,
    kiloampere,
  ];
}

