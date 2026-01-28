import '../quantity.dart';
import '../unit.dart';

/// {@template length_units.class}
/// Единицы измерения длины.
/// 
/// Базовая единица: метр (m).
/// {@endtemplate}
class LengthUnits {
  /// Метр (базовая единица)
  static const meter = Unit(
    id: 'm',
    symbol: 'м',
    quantity: Quantity.length,
    toBase: 1.0,
  );

  /// Миллиметр
  static const millimeter = Unit(
    id: 'mm',
    symbol: 'мм',
    quantity: Quantity.length,
    toBase: 0.001,
  );

  /// Сантиметр
  static const centimeter = Unit(
    id: 'cm',
    symbol: 'см',
    quantity: Quantity.length,
    toBase: 0.01,
  );

  /// Километр
  static const kilometer = Unit(
    id: 'km',
    symbol: 'км',
    quantity: Quantity.length,
    toBase: 1000.0,
  );

  /// Дюйм
  static const inch = Unit(
    id: 'in',
    symbol: 'дюйм',
    quantity: Quantity.length,
    toBase: 0.0254,
  );

  /// Фут
  static const foot = Unit(
    id: 'ft',
    symbol: 'фут',
    quantity: Quantity.length,
    toBase: 0.3048,
  );

  /// Ярд
  static const yard = Unit(
    id: 'yd',
    symbol: 'ярд',
    quantity: Quantity.length,
    toBase: 0.9144,
  );

  /// Миля
  static const mile = Unit(
    id: 'mi',
    symbol: 'мили',
    quantity: Quantity.length,
    toBase: 1609.344,
  );

  /// Все единицы длины
  static const all = [
    millimeter,
    centimeter,
    meter,
    kilometer,
    inch,
    foot,
    yard,
    mile,
  ];
}

