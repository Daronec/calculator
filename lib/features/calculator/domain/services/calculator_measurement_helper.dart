import 'package:calc/features/app/domain/entities/measurement_system.dart';

/// {@template calculator_measurement_helper.class}
/// Вспомогательный класс для выбора единиц измерения в калькуляторе
/// на основе системы единиц измерения.
/// 
/// Возвращает единицы в формате, используемом UnitConversionService.
/// {@endtemplate}
class CalculatorMeasurementHelper {
  /// Получить базовую единицу измерения длины для системы
  /// 
  /// Возвращает единицу в формате, используемом UnitConversionService.
  static String getBaseLengthUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'm'; // метры
      case MeasurementSystem.imperial:
        return 'feet'; // футы
      case MeasurementSystem.english:
        return 'yard'; // ярды
    }
  }

  /// Получить базовую единицу измерения площади для системы
  static String getBaseAreaUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'square meter'; // квадратные метры
      case MeasurementSystem.imperial:
        return 'square feet'; // квадратные футы
      case MeasurementSystem.english:
        return 'square meter'; // квадратные метры (английская система не имеет специальной единицы площади)
    }
  }

  /// Получить базовую единицу измерения объема для системы
  static String getBaseVolumeUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'cubic meter'; // кубические метры
      case MeasurementSystem.imperial:
        return 'cubic feet'; // кубические футы
      case MeasurementSystem.english:
        return 'cubic meter'; // кубические метры (английская система не имеет специальной единицы объема)
    }
  }

  /// Получить базовую единицу измерения массы для системы
  static String getBaseMassUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'kg'; // килограммы
      case MeasurementSystem.imperial:
        return 'pound'; // фунты
      case MeasurementSystem.english:
        return 'pound'; // фунты (английская система использует фунты)
    }
  }

  /// Получить базовую единицу измерения температуры для системы
  static String getBaseTemperatureUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'celsius'; // Цельсий
      case MeasurementSystem.imperial:
        return 'fahrenheit'; // Фаренгейт
      case MeasurementSystem.english:
        return 'fahrenheit'; // Фаренгейт
    }
  }

  /// Получить базовую единицу измерения потока для системы
  static String getBaseFlowUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'm3/s'; // кубические метры в секунду
      case MeasurementSystem.imperial:
        return 'gpm'; // галлоны в минуту
      case MeasurementSystem.english:
        return 'm3/s'; // кубические метры в секунду
    }
  }

  /// Определить тип единицы измерения и вернуть базовую единицу для системы
  /// 
  /// Анализирует единицу измерения и определяет её тип (длина, площадь, объем, масса, температура, поток),
  /// затем возвращает соответствующую базовую единицу для сохраненной системы.
  static String? getBaseUnitForUnit(String unit, MeasurementSystem system) {
    final normalizedUnit = unit.toLowerCase();

    // Длина
    if (_isLengthUnit(normalizedUnit)) {
      return getBaseLengthUnit(system);
    }

    // Площадь
    if (_isAreaUnit(normalizedUnit)) {
      return getBaseAreaUnit(system);
    }

    // Объем
    if (_isVolumeUnit(normalizedUnit)) {
      return getBaseVolumeUnit(system);
    }

    // Масса
    if (_isMassUnit(normalizedUnit)) {
      return getBaseMassUnit(system);
    }

    // Температура
    if (_isTemperatureUnit(normalizedUnit)) {
      return getBaseTemperatureUnit(system);
    }

    // Поток
    if (_isFlowUnit(normalizedUnit)) {
      return getBaseFlowUnit(system);
    }

    return null;
  }

  /// Проверка, является ли единица единицей длины
  static bool _isLengthUnit(String unit) {
    return unit == 'feet' ||
        unit == 'ft' ||
        unit == 'inch' ||
        unit == 'in' ||
        unit == 'mm' ||
        unit == 'cm' ||
        unit == 'm' ||
        unit == 'km' ||
        unit == 'yard';
  }

  /// Проверка, является ли единица единицей площади
  static bool _isAreaUnit(String unit) {
    return unit.contains('square') ||
        unit.contains('sq') ||
        unit.contains('area');
  }

  /// Проверка, является ли единица единицей объема
  static bool _isVolumeUnit(String unit) {
    return unit.contains('cubic') ||
        unit.contains('cu') ||
        unit == 'liter' ||
        unit == 'l' ||
        unit == 'gallon';
  }

  /// Проверка, является ли единица единицей массы
  static bool _isMassUnit(String unit) {
    return unit == 'pound' ||
        unit == 'lb' ||
        unit == 'kg' ||
        unit == 'gram' ||
        unit == 'g' ||
        unit == 'ounce' ||
        unit == 'oz';
  }

  /// Проверка, является ли единица единицей температуры
  static bool _isTemperatureUnit(String unit) {
    return unit == 'celsius' ||
        unit == 'c' ||
        unit == 'fahrenheit' ||
        unit == 'f' ||
        unit == 'kelvin' ||
        unit == 'k';
  }

  /// Проверка, является ли единица единицей потока
  static bool _isFlowUnit(String unit) {
    return unit == 'cfm' ||
        unit == 'cfs' ||
        unit == 'gpm' ||
        unit == 'm3/s' ||
        unit == 'l/s';
  }
}

