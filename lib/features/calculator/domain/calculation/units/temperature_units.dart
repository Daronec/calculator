import 'package:calc/core/units/unit.dart';
import 'package:calc/core/units/temperature_unit.dart';

/// {@template temperature_units_helper.class}
/// Вспомогательные функции для работы с температурными единицами.
///
/// Предоставляет методы для проверки типа единиц и работы с температурными дельтами.
/// {@endtemplate}
class TemperatureUnitsHelper {
  /// Проверить, является ли единица измерения температурной.
  ///
  /// Температурные единицы требуют аффинного преобразования (с offset).
  static bool isTemperature(Unit unit) {
    return unit is TemperatureUnit;
  }

  /// Проверить, является ли единица измерения температурной дельтой.
  ///
  /// Температурные дельты (разности температур) используют линейное преобразование,
  /// так как offset компенсируется при вычитании.
  static bool isTemperatureDelta(Unit unit) {
    // TODO: Добавить поддержку температурных дельт, если потребуется
    // Пока возвращаем false, так как дельты не реализованы
    return false;
  }

  /// Проверить, можно ли смешивать две единицы измерения.
  ///
  /// Запрещает смешивание температур с другими единицами (кроме температурных дельт).
  static bool canMix(Unit from, Unit to) {
    final fromIsTemp = isTemperature(from);
    final toIsTemp = isTemperature(to);
    final fromIsDelta = isTemperatureDelta(from);
    final toIsDelta = isTemperatureDelta(to);

    // Обе единицы - температуры: OK
    if (fromIsTemp && toIsTemp) return true;

    // Обе единицы - дельты: OK
    if (fromIsDelta && toIsDelta) return true;

    // Одна температура, другая - нет: запрещено
    if (fromIsTemp || toIsTemp) return false;

    // Обе единицы - не температуры: OK
    return true;
  }
}

