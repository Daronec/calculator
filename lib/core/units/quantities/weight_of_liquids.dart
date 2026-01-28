import '../quantity.dart';
import '../unit.dart';

/// {@template weight_of_liquids_units.class}
/// Единицы измерения веса жидкостей.
/// 
/// Базовая единица: Килограмм на литр (kg/L).
/// {@endtemplate}
class WeightOfLiquidsUnits {
  /// Килограмм на литр (базовая единица)
  static const kilogramPerLiter = Unit(
    id: 'kg_l',
    symbol: 'кг/л',
    quantity: Quantity.weightOfLiquids,
    toBase: 1.0,
  );

  /// Грамм на миллилитр
  static const gramPerMilliliter = Unit(
    id: 'g_ml',
    symbol: 'г/мл',
    quantity: Quantity.weightOfLiquids,
    toBase: 1.0,
  );

  /// Фунт на галлон
  static const poundPerGallon = Unit(
    id: 'lb_gal',
    symbol: 'lb/гал',
    quantity: Quantity.weightOfLiquids,
    toBase: 0.119826,
  );

  /// Унция на галлон
  static const ouncePerGallon = Unit(
    id: 'oz_gal',
    symbol: 'унция/гал',
    quantity: Quantity.weightOfLiquids,
    toBase: 0.00748915,
  );

  /// Все единицы веса жидкостей
  static const all = [
    kilogramPerLiter,
    gramPerMilliliter,
    poundPerGallon,
    ouncePerGallon,
  ];
}

