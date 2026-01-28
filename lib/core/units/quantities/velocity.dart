import '../quantity.dart';
import '../unit.dart';

/// {@template velocity_units.class}
/// Единицы измерения скорости.
/// 
/// Базовая единица: Метр в секунду (m/s).
/// {@endtemplate}
class VelocityUnits {
  /// Метр в секунду (базовая единица)
  static const meterPerSecond = Unit(
    id: 'm_s',
    symbol: 'м/с',
    quantity: Quantity.velocity,
    toBase: 1.0,
  );

  /// Метр в минуту
  static const meterPerMinute = Unit(
    id: 'm_min',
    symbol: 'м/мин',
    quantity: Quantity.velocity,
    toBase: 1.0 / 60.0,
  );

  /// Фут в минуту
  static const footPerMinute = Unit(
    id: 'ft_min',
    symbol: 'фут/мин',
    quantity: Quantity.velocity,
    toBase: 0.00508, // 1 фут/мин = 0.00508 м/с
  );

  /// Все единицы скорости
  static const all = [
    meterPerMinute,
    footPerMinute,
    meterPerSecond,
  ];
}

