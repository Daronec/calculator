import '../quantity.dart';
import '../unit.dart';

/// {@template flow_rate_units.class}
/// Единицы измерения скорости потока.
/// 
/// Базовая единица: Кубический метр в секунду (m³/s).
/// {@endtemplate}
class FlowRateUnits {
  /// Кубический метр в секунду (базовая единица)
  static const cubicMeterPerSecond = Unit(
    id: 'm3s',
    symbol: 'м³/с',
    quantity: Quantity.flowRate,
    toBase: 1.0,
  );

  /// Литры в секунду
  static const literPerSecond = Unit(
    id: 'lps',
    symbol: 'л/с',
    quantity: Quantity.flowRate,
    toBase: 0.001,
  );

  /// Кубические метры в час
  static const cubicMeterPerHour = Unit(
    id: 'm3h',
    symbol: 'м³/ч',
    quantity: Quantity.flowRate,
    toBase: 0.000277778,
  );

  /// Галлоны в минуту
  static const gallonPerMinute = Unit(
    id: 'gpm',
    symbol: 'гал/мин',
    quantity: Quantity.flowRate,
    toBase: 0.0000630902,
  );

  /// Кубические футы в минуту
  static const cubicFootPerMinute = Unit(
    id: 'cfm',
    symbol: 'куб.фт/мин',
    quantity: Quantity.flowRate,
    toBase: 0.000471947,
  );

  /// Кубические футы в секунду
  static const cubicFootPerSecond = Unit(
    id: 'cfs',
    symbol: 'куб.фт/сек',
    quantity: Quantity.flowRate,
    toBase: 0.0283168,
  );

  /// Все единицы скорости потока
  static const all = [
    literPerSecond,
    cubicMeterPerHour,
    gallonPerMinute,
    cubicFootPerMinute,
    cubicFootPerSecond,
    cubicMeterPerSecond,
  ];
}

