import '../quantity.dart';
import '../unit.dart';

/// {@template density_units.class}
/// Единицы измерения плотности.
/// 
/// Базовая единица: Килограмм на кубический метр (kg/m³).
/// {@endtemplate}
class DensityUnits {
  /// Килограмм на кубический метр (базовая единица)
  static const kilogramPerCubicMeter = Unit(
    id: 'kg_m3',
    symbol: 'кг/м³',
    quantity: Quantity.density,
    toBase: 1.0,
  );

  /// Грамм на кубический сантиметр
  static const gramPerCubicCentimeter = Unit(
    id: 'g_cm3',
    symbol: 'г/см³',
    quantity: Quantity.density,
    toBase: 1000.0,
  );

  /// Фунт на кубический фут
  static const poundPerCubicFoot = Unit(
    id: 'lb_ft3',
    symbol: 'lb/ft³',
    quantity: Quantity.density,
    toBase: 16.0185,
  );

  /// Грамм на миллилитр
  static const gramPerMilliliter = Unit(
    id: 'g_ml',
    symbol: 'г/мл',
    quantity: Quantity.density,
    toBase: 1000.0,
  );

  /// Все единицы плотности
  static const all = [
    kilogramPerCubicMeter,
    gramPerCubicCentimeter,
    poundPerCubicFoot,
    gramPerMilliliter,
  ];
}

