import '../quantity.dart';
import '../unit.dart';

/// {@template dimensionless_units.class}
/// Безразмерные единицы (проценты, коэффициенты).
/// 
/// Базовая единица: единица (1.0).
/// {@endtemplate}
class DimensionlessUnits {
  /// Единица (базовая единица)
  static const unit = Unit(
    id: 'unit',
    symbol: '',
    quantity: Quantity.dimensionless,
    toBase: 1.0,
  );

  /// Процент
  static const percent = Unit(
    id: 'percent',
    symbol: '%',
    quantity: Quantity.dimensionless,
    toBase: 0.01,
  );

  /// Градус (для углов)
  static const degree = Unit(
    id: 'degree',
    symbol: '°',
    quantity: Quantity.dimensionless,
    toBase: 1.0, // Градусы хранятся как есть, без конвертации
  );

  /// Все безразмерные единицы
  static const all = [
    percent,
    degree,
    unit,
  ];
}

