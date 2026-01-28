import 'package:calc/core/units/temperature_unit.dart';
import 'package:calc/core/units/unit.dart';
import 'package:calc/features/calculator/domain/calculation/units/physical_quantity_kind.dart';

/// {@template unit_physical_kind.class}
/// Расширение для определения типа физической величины единицы измерения.
///
/// Это domain-метаданные, не UI-логика.
/// Используется для определения допустимых операций.
/// {@endtemplate}
extension UnitPhysicalKind on Unit {
  /// Определить тип физической величины для единицы измерения.
  ///
  /// Температурные единицы (TemperatureUnit) определяются как [PhysicalQuantityKind.temperature].
  /// Единицы с префиксом 'd' (дельта) определяются как [PhysicalQuantityKind.temperatureDelta].
  /// Остальные единицы - [PhysicalQuantityKind.scalar].
  PhysicalQuantityKind get physicalKind {
    // Температурные единицы требуют аффинного преобразования
    if (this is TemperatureUnit) {
      return PhysicalQuantityKind.temperature;
    }

    // Температурные дельты (пока не реализованы, но готовим место)
    // TODO: Добавить поддержку температурных дельт, если потребуется
    // if (id.startsWith('d') || id.startsWith('delta')) {
    //   return PhysicalQuantityKind.temperatureDelta;
    // }

    // Остальные единицы - скалярные
    return PhysicalQuantityKind.scalar;
  }
}

