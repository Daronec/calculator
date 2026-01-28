import '../quantity.dart';
import '../unit.dart';

/// {@template electrical_voltage_units.class}
/// Единицы измерения электрического напряжения.
/// 
/// Базовая единица: Вольт (V).
/// {@endtemplate}
class ElectricalVoltageUnits {
  /// Вольт (базовая единица)
  static const volt = Unit(
    id: 'v',
    symbol: 'В',
    quantity: Quantity.electricalVoltage,
    toBase: 1.0,
  );

  /// Милливольт
  static const millivolt = Unit(
    id: 'mv',
    symbol: 'мВ',
    quantity: Quantity.electricalVoltage,
    toBase: 0.001,
  );

  /// Киловольт
  static const kilovolt = Unit(
    id: 'kv',
    symbol: 'кВ',
    quantity: Quantity.electricalVoltage,
    toBase: 1000.0,
  );

  /// Все единицы электрического напряжения
  static const all = [
    millivolt,
    volt,
    kilovolt,
  ];
}

