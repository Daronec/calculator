import '../quantity.dart';
import '../unit.dart';

/// {@template weight_units.class}
/// Единицы измерения массы/веса.
/// 
/// Базовая единица: Килограмм (kg).
/// {@endtemplate}
class WeightUnits {
  /// Килограмм (базовая единица)
  static const kilogram = Unit(
    id: 'kg',
    symbol: 'кг',
    quantity: Quantity.weight,
    toBase: 1.0,
  );

  /// Грамм
  static const gram = Unit(
    id: 'g',
    symbol: 'г',
    quantity: Quantity.weight,
    toBase: 0.001,
  );

  /// Тонна
  static const ton = Unit(
    id: 't',
    symbol: 'т',
    quantity: Quantity.weight,
    toBase: 1000.0,
  );

  /// Фунт
  static const pound = Unit(
    id: 'lb',
    symbol: 'фунт',
    quantity: Quantity.weight,
    toBase: 0.453592,
  );

  /// Унция
  static const ounce = Unit(
    id: 'oz',
    symbol: 'унция',
    quantity: Quantity.weight,
    toBase: 0.0283495,
  );

  /// Стоун
  static const stone = Unit(
    id: 'st',
    symbol: 'стоун',
    quantity: Quantity.weight,
    toBase: 6.35029,
  );

  /// Все единицы массы/веса
  static const all = [
    gram,
    kilogram,
    ton,
    ounce,
    pound,
    stone,
  ];
}

