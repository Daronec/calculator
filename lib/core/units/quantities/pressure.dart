import '../quantity.dart';
import '../unit.dart';

/// {@template pressure_units.class}
/// Единицы измерения давления.
/// 
/// Базовая единица: Паскаль (Pa).
/// {@endtemplate}
class PressureUnits {
  /// Паскаль (базовая единица)
  static const pascal = Unit(
    id: 'pa',
    symbol: 'Па',
    quantity: Quantity.pressure,
    toBase: 1.0,
  );

  /// Килопаскаль
  static const kilopascal = Unit(
    id: 'kpa',
    symbol: 'кПа',
    quantity: Quantity.pressure,
    toBase: 1000.0,
  );

  /// Бар
  static const bar = Unit(
    id: 'bar',
    symbol: 'бар',
    quantity: Quantity.pressure,
    toBase: 100000.0,
  );

  /// Атмосфера
  static const atmosphere = Unit(
    id: 'atm',
    symbol: 'атм',
    quantity: Quantity.pressure,
    toBase: 101325.0,
  );

  /// PSI (фунт на квадратный дюйм)
  static const psi = Unit(
    id: 'psi',
    symbol: 'psi',
    quantity: Quantity.pressure,
    toBase: 6894.76,
  );

  /// Миллиметр ртутного столба
  static const millimeterOfMercury = Unit(
    id: 'mmhg',
    symbol: 'мм рт.ст.',
    quantity: Quantity.pressure,
    toBase: 133.322,
  );

  /// Дюйм ртутного столба
  static const inchOfMercury = Unit(
    id: 'inhg',
    symbol: 'дюйм рт.ст.',
    quantity: Quantity.pressure,
    toBase: 3386.39,
  );

  /// Все единицы давления
  static const all = [
    pascal,
    kilopascal,
    bar,
    atmosphere,
    psi,
    millimeterOfMercury,
    inchOfMercury,
  ];
}

