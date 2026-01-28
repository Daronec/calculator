import '../quantity.dart';
import '../unit.dart';

/// {@template volume_units.class}
/// Единицы измерения объема.
/// 
/// Базовая единица: Кубический метр (m³).
/// {@endtemplate}
class VolumeUnits {
  /// Кубический метр (базовая единица)
  static const cubicMeter = Unit(
    id: 'm3',
    symbol: 'м³',
    quantity: Quantity.volume,
    toBase: 1.0,
  );

  /// Кубический сантиметр
  static const cubicCentimeter = Unit(
    id: 'cm3',
    symbol: 'см³',
    quantity: Quantity.volume,
    toBase: 0.000001,
  );

  /// Литр
  static const liter = Unit(
    id: 'l',
    symbol: 'л',
    quantity: Quantity.volume,
    toBase: 0.001, // 1 литр = 0.001 м³
  );

  /// Галлон (US)
  static const gallon = Unit(
    id: 'gal',
    symbol: 'гал',
    quantity: Quantity.volume,
    toBase: 0.003785411784, // 1 галлон (US) = 3.785411784 литра = 0.003785411784 м³
  );

  /// Кубический метр в час
  static const cubicMeterPerHour = Unit(
    id: 'm3h',
    symbol: 'м³/ч',
    quantity: Quantity.volume,
    toBase: 1.0 / 3600.0, // Конвертируем в м³/с для базовой единицы
  );

  /// Кубический метр в секунду
  static const cubicMeterPerSecond = Unit(
    id: 'm3s',
    symbol: 'м³/с',
    quantity: Quantity.volume,
    toBase: 1.0,
  );

  /// Кубический фут в минуту (CFM)
  static const cubicFootPerMinute = Unit(
    id: 'cfm',
    symbol: 'CFM',
    quantity: Quantity.volume,
    toBase: 0.000471947, // CFM в м³/с
  );

  /// Кубический фут в секунду
  static const cubicFootPerSecond = Unit(
    id: 'cfs',
    symbol: 'CFS',
    quantity: Quantity.volume,
    toBase: 0.0283168, // CFS в м³/с
  );

  /// Все единицы объема
  static const all = [
    cubicCentimeter,
    liter,
    gallon,
    cubicMeter,
    cubicMeterPerHour,
    cubicMeterPerSecond,
    cubicFootPerMinute,
    cubicFootPerSecond,
  ];
}

