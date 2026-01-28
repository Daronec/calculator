import '../quantity.dart';
import '../unit.dart';

/// {@template moment_units.class}
/// Единицы измерения момента.
/// 
/// Базовая единица: Ньютон-метр (N·m).
/// {@endtemplate}
class MomentUnits {
  /// Ньютон-метр (базовая единица)
  static const newtonMeter = Unit(
    id: 'nm',
    symbol: 'Н·м',
    quantity: Quantity.moment,
    toBase: 1.0,
  );

  /// Килограмм-сила-метр
  static const kilogramForceMeter = Unit(
    id: 'kgfm',
    symbol: 'кгс·м',
    quantity: Quantity.moment,
    toBase: 9.80665,
  );

  /// Фут-фунт
  static const footPound = Unit(
    id: 'ftlb',
    symbol: 'фут-фунт',
    quantity: Quantity.moment,
    toBase: 1.35582,
  );

  /// Дюйм-фунт
  static const inchPound = Unit(
    id: 'inlb',
    symbol: 'дюйм-фунт',
    quantity: Quantity.moment,
    toBase: 0.112985,
  );

  /// Все единицы момента
  static const all = [
    newtonMeter,
    kilogramForceMeter,
    footPound,
    inchPound,
  ];
}

