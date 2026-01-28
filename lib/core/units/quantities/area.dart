import '../quantity.dart';
import '../unit.dart';

/// {@template area_units.class}
/// Единицы измерения площади.
/// 
/// Базовая единица: Квадратный метр (m²).
/// {@endtemplate}
class AreaUnits {
  /// Квадратный метр (базовая единица)
  static const squareMeter = Unit(
    id: 'm2',
    symbol: 'м²',
    quantity: Quantity.area,
    toBase: 1.0,
  );

  /// Квадратный сантиметр
  static const squareCentimeter = Unit(
    id: 'cm2',
    symbol: 'см²',
    quantity: Quantity.area,
    toBase: 0.0001,
  );

  /// Квадратный километр
  static const squareKilometer = Unit(
    id: 'km2',
    symbol: 'км²',
    quantity: Quantity.area,
    toBase: 1000000.0,
  );

  /// Квадратный дюйм
  static const squareInch = Unit(
    id: 'in2',
    symbol: 'дюйм²',
    quantity: Quantity.area,
    toBase: 0.00064516,
  );

  /// Квадратный фут
  static const squareFoot = Unit(
    id: 'ft2',
    symbol: 'фут²',
    quantity: Quantity.area,
    toBase: 0.092903,
  );

  /// Квадратный ярд
  static const squareYard = Unit(
    id: 'yd2',
    symbol: 'ярд²',
    quantity: Quantity.area,
    toBase: 0.836127,
  );

  /// Все единицы площади
  static const all = [
    squareCentimeter,
    squareMeter,
    squareKilometer,
    squareInch,
    squareFoot,
    squareYard,
  ];
}

