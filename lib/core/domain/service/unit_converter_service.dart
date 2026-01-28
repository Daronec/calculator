import 'package:calc/core/domain/entities/unit.dart';
import 'package:calc/core/domain/entities/unit_category.dart';

/// {@template unit_converter_service.class}
/// Сервис для конвертации единиц измерения.
/// {@endtemplate}
class UnitConverterService {
  /// Словарь единиц по категориям
  static final Map<UnitCategory, List<Unit>> _units = {
    UnitCategory.length: [
      const Unit(id: 'mm', name: 'Миллиметр', symbol: 'мм', factor: 0.001),
      const Unit(id: 'cm', name: 'Сантиметр', symbol: 'см', factor: 0.01),
      const Unit(id: 'm', name: 'Метр', symbol: 'м', factor: 1.0),
      const Unit(id: 'km', name: 'Километр', symbol: 'км', factor: 1000.0),
      const Unit(id: 'in', name: 'Дюйм', symbol: 'дюйм', factor: 0.0254),
      const Unit(id: 'ft', name: 'Фут', symbol: 'фут', factor: 0.3048),
      const Unit(id: 'yd', name: 'Ярд', symbol: 'ярд', factor: 0.9144),
      const Unit(id: 'mi', name: 'Мили', symbol: 'мили', factor: 1609.344),
    ],
    
    UnitCategory.mass: [
      const Unit(id: 'mg', name: 'Миллиграмм', symbol: 'мг', factor: 0.000001),
      const Unit(id: 'g', name: 'Грамм', symbol: 'г', factor: 0.001),
      const Unit(id: 'kg', name: 'Килограмм', symbol: 'кг', factor: 1.0),
      const Unit(id: 't', name: 'Тонна', symbol: 'т', factor: 1000.0),
      const Unit(id: 'oz', name: 'Унция', symbol: 'унция', factor: 0.0283495),
      const Unit(id: 'lb', name: 'Фунт', symbol: 'фунт', factor: 0.453592),
      const Unit(id: 'st', name: 'Стоун', symbol: 'стоун', factor: 6.35029),
    ],
    
    UnitCategory.time: [
      const Unit(id: 'ms', name: 'Миллисекунда', symbol: 'мс', factor: 0.001),
      const Unit(id: 's', name: 'Секунда', symbol: 'с', factor: 1.0),
      const Unit(id: 'min', name: 'Минута', symbol: 'мин', factor: 60.0),
      const Unit(id: 'h', name: 'Час', symbol: 'ч', factor: 3600.0),
      const Unit(id: 'day', name: 'День', symbol: 'день', factor: 86400.0),
      const Unit(id: 'week', name: 'Неделя', symbol: 'неделя', factor: 604800.0),
      const Unit(id: 'month', name: 'Месяц', symbol: 'месяц', factor: 2629746.0),
      const Unit(id: 'year', name: 'Год', symbol: 'год', factor: 31556952.0),
    ],
    
    UnitCategory.temperature: [
      const Unit(id: 'c', name: 'Цельсий', symbol: '°C', factor: 1.0, offset: 0.0),
      const Unit(id: 'f', name: 'Фаренгейт', symbol: '°F', factor: 5.0/9.0, offset: -32.0),
      const Unit(id: 'k', name: 'Кельвин', symbol: 'K', factor: 1.0, offset: -273.15),
    ],
  };

  /// Получает список единиц для категории
  List<Unit> getUnitsForCategory(UnitCategory category) {
    return _units[category] ?? [];
  }

  /// Получает единицу по ID и категории
  Unit? getUnitById(UnitCategory category, String unitId) {
    final units = _units[category];
    if (units == null) return null;
    
    try {
      return units.firstWhere((unit) => unit.id == unitId);
    } catch (e) {
      return null;
    }
  }

  /// Конвертирует значение между единицами
  double convert({
    required UnitCategory category,
    required String fromUnitId,
    required String toUnitId,
    required double value,
  }) {
    final fromUnit = getUnitById(category, fromUnitId);
    final toUnit = getUnitById(category, toUnitId);
    
    if (fromUnit == null || toUnit == null) {
      throw ArgumentError('Неизвестная единица измерения');
    }

    // Для температуры используем специальную логику
    if (category == UnitCategory.temperature) {
      return _convertTemperature(fromUnit, toUnit, value);
    }

    // Для остальных единиц: value -> базовая единица -> целевая единица
    final baseValue = fromUnit.toBase(value);
    return toUnit.fromBase(baseValue);
  }

  /// Специальная конвертация для температуры
  double _convertTemperature(Unit fromUnit, Unit toUnit, double value) {
    // Конвертируем в Цельсий как базовую единицу
    double celsius;
    
    switch (fromUnit.id) {
      case 'c':
        celsius = value;
        break;
      case 'f':
        celsius = (value - 32) * 5 / 9;
        break;
      case 'k':
        celsius = value - 273.15;
        break;
      default:
        throw ArgumentError('Неизвестная температурная единица: ${fromUnit.id}');
    }

    // Конвертируем из Цельсия в целевую единицу
    switch (toUnit.id) {
      case 'c':
        return celsius;
      case 'f':
        return celsius * 9 / 5 + 32;
      case 'k':
        return celsius + 273.15;
      default:
        throw ArgumentError('Неизвестная температурная единица: ${toUnit.id}');
    }
  }

  /// Получает все доступные категории
  List<UnitCategory> getAllCategories() {
    return UnitCategory.values;
  }
}
