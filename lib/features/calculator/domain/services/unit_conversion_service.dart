/// {@template unit_conversion_service.class}
/// Сервис для конвертации единиц измерения.
/// Отвечает за преобразование между различными единицами измерения.
/// 
/// @deprecated Используйте IUnitConversionService из unit_conversion_service_v2.dart
/// Старый сервис будет удален после завершения рефакторинга (ШАГ 3).
/// 
/// Новый сервис упрощен до двух методов: toSI и fromSI.
/// Все расчеты выполняются в SI единицах внутри CalculatorEngine.
/// {@endtemplate}
/// 
/// @deprecated Используйте IUnitConversionService из unit_conversion_service_v2.dart
@Deprecated('Используйте IUnitConversionService из unit_conversion_service_v2.dart')
abstract interface class IUnitConversionService {
  /// Исходная единица измерения
  String get sourceUnit;
  
  /// Установить исходную единицу
  void setSourceUnit(String unit);
  
  /// Выполнить конвертацию
  double convert(double value, String fromUnit, String toUnit);
  
  /// Конвертировать в базовую единицу
  double convertToBaseUnit(double value, String unit);
  
  /// Конвертировать из базовой единицы
  double convertFromBaseUnit(double value, String unit);
  
  /// Получить коэффициент конвертации
  double getConversionFactor(String fromUnit, String toUnit);
  
  /// Проверить, поддерживается ли единица измерения
  bool isUnitSupported(String unit);
  
  /// Получить список поддерживаемых единиц
  List<String> getSupportedUnits();
}

/// {@macro unit_conversion_service.class}
/// 
/// @deprecated Используйте UnitConversionService из unit_conversion_service_v2.dart
@Deprecated('Используйте UnitConversionService из unit_conversion_service_v2.dart')
final class UnitConversionService implements IUnitConversionService {
  String _sourceUnit = '';

  @override
  String get sourceUnit => _sourceUnit;

  @override
  void setSourceUnit(String unit) {
    _sourceUnit = unit;
  }

  @override
  double convert(double value, String fromUnit, String toUnit) {
    if (fromUnit == toUnit) return value;
    
    final baseValue = convertToBaseUnit(value, fromUnit);
    return convertFromBaseUnit(baseValue, toUnit);
  }

  @override
  double convertToBaseUnit(double value, String unit) {
    switch (unit.toLowerCase()) {
      // Длина
      case 'feet':
      case 'ft':
        return value * 0.3048; // футы в метры
      case 'inch':
      case 'in':
        return value * 0.0254; // дюймы в метры
      case 'mm':
        return value * 0.001; // миллиметры в метры
      case 'cm':
        return value * 0.01; // сантиметры в метры
      case 'm':
        return value; // метры (базовая единица)
      case 'km':
        return value * 1000; // километры в метры
      case 'yard':
        return value * 0.9144; // ярды в метры
      
      // Площадь
      case 'square feet':
      case 'sq ft':
        return value * 0.092903; // квадратные футы в квадратные метры
      case 'square inch':
      case 'sq in':
        return value * 0.00064516; // квадратные дюймы в квадратные метры
      case 'square meter':
      case 'sq m':
        return value; // квадратные метры (базовая единица)
      
      // Объем
      case 'cubic feet':
      case 'cu ft':
        return value * 0.0283168; // кубические футы в кубические метры
      case 'cubic inch':
      case 'cu in':
        return value * 0.000016387; // кубические дюймы в кубические метры
      case 'cubic meter':
      case 'cu m':
        return value; // кубические метры (базовая единица)
      case 'liter':
      case 'l':
        return value * 0.001; // литры в кубические метры
      case 'gallon':
        return value * 0.003785411784; // галлоны в кубические метры (1 галлон US = 3.785411784 литра)
      
      // Масса
      case 'pound':
      case 'lb':
        return value * 0.453592; // фунты в килограммы
      case 'kg':
        return value; // килограммы (базовая единица)
      case 'gram':
      case 'g':
        return value * 0.001; // граммы в килограммы
      case 'ounce':
      case 'oz':
        return value * 0.0283495; // унции в килограммы
      
      // Температура
      case 'celsius':
      case 'c':
        return value; // Цельсий (базовая единица)
      case 'fahrenheit':
      case 'f':
        return (value - 32) * 5 / 9; // Фаренгейт в Цельсий
      case 'kelvin':
      case 'k':
        return value - 273.15; // Кельвин в Цельсий
      
      // Давление
      case 'psi':
        return value * 6894.76; // PSI в Паскали
      case 'pa':
        return value; // Паскали (базовая единица)
      case 'bar':
        return value * 100000; // Бары в Паскали
      case 'atm':
        return value * 101325; // Атмосферы в Паскали
      
      // Скорость
      case 'mph':
        return value * 0.44704; // мили/час в м/с
      case 'm/s':
        return value; // м/с (базовая единица)
      case 'km/h':
        return value * 0.277778; // км/ч в м/с
      case 'ft/s':
        return value * 0.3048; // футы/сек в м/с
      
      // Поток
      case 'cfm':
        return value * 0.000471947; // CFM в м³/с
      case 'cfs':
        return value * 0.0283168; // CFS (куб.фут/сек) в м³/с
      case 'gpm':
        return value * 0.00006309; // GPM (галлоны/мин) в м³/с
      case 'm3/s':
        return value; // м³/с (базовая единица)
      case 'l/s':
        return value * 0.001; // л/с в м³/с
      
      default:
        throw Exception('Неподдерживаемая единица измерения: $unit');
    }
  }

  @override
  double convertFromBaseUnit(double value, String unit) {
    switch (unit.toLowerCase()) {
      // Длина
      case 'feet':
      case 'ft':
        return value / 0.3048; // метры в футы
      case 'inch':
      case 'in':
        return value / 0.0254; // метры в дюймы
      case 'mm':
        return value / 0.001; // метры в миллиметры
      case 'cm':
        return value / 0.01; // метры в сантиметры
      case 'm':
        return value; // метры (базовая единица)
      case 'km':
        return value / 1000; // метры в километры
      case 'yard':
        return value / 0.9144; // метры в ярды
      
      // Площадь
      case 'square feet':
      case 'sq ft':
        return value / 0.092903; // квадратные метры в квадратные футы
      case 'square inch':
      case 'sq in':
        return value / 0.00064516; // квадратные метры в квадратные дюймы
      case 'square meter':
      case 'sq m':
        return value; // квадратные метры (базовая единица)
      
      // Объем
      case 'cubic feet':
      case 'cu ft':
        return value / 0.0283168; // кубические метры в кубические футы
      case 'cubic inch':
      case 'cu in':
        return value / 0.000016387; // кубические метры в кубические дюймы
      case 'cubic meter':
      case 'cu m':
        return value; // кубические метры (базовая единица)
      case 'liter':
      case 'l':
        return value / 0.001; // кубические метры в литры
      case 'gallon':
        return value / 0.003785411784; // кубические метры в галлоны (1 галлон US = 3.785411784 литра)
      
      // Масса
      case 'pound':
      case 'lb':
        return value / 0.453592; // килограммы в фунты
      case 'kg':
        return value; // килограммы (базовая единица)
      case 'gram':
      case 'g':
        return value / 0.001; // килограммы в граммы
      case 'ounce':
      case 'oz':
        return value / 0.0283495; // килограммы в унции
      
      // Температура
      case 'celsius':
      case 'c':
        return value; // Цельсий (базовая единица)
      case 'fahrenheit':
      case 'f':
        return value * 9 / 5 + 32; // Цельсий в Фаренгейт
      case 'kelvin':
      case 'k':
        return value + 273.15; // Цельсий в Кельвин
      
      // Давление
      case 'psi':
        return value / 6894.76; // Паскали в PSI
      case 'pa':
        return value; // Паскали (базовая единица)
      case 'bar':
        return value / 100000; // Паскали в Бары
      case 'atm':
        return value / 101325; // Паскали в Атмосферы
      
      // Скорость
      case 'mph':
        return value / 0.44704; // м/с в мили/час
      case 'm/s':
        return value; // м/с (базовая единица)
      case 'km/h':
        return value / 0.277778; // м/с в км/ч
      case 'ft/s':
        return value / 0.3048; // м/с в футы/сек
      
      // Поток
      case 'cfm':
        return value / 0.000471947; // м³/с в CFM
      case 'cfs':
        return value / 0.0283168; // м³/с в CFS (куб.фут/сек)
      case 'gpm':
        return value / 0.00006309; // м³/с в GPM (галлоны/мин)
      case 'm3/s':
        return value; // м³/с (базовая единица)
      case 'l/s':
        return value / 0.001; // м³/с в л/с
      
      default:
        throw Exception('Неподдерживаемая единица измерения: $unit');
    }
  }

  @override
  double getConversionFactor(String fromUnit, String toUnit) {
    if (fromUnit == toUnit) return 1.0;
    
    final baseValue = convertToBaseUnit(1.0, fromUnit);
    return convertFromBaseUnit(baseValue, toUnit);
  }

  @override
  bool isUnitSupported(String unit) {
    try {
      convertToBaseUnit(1.0, unit);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  List<String> getSupportedUnits() {
    return [
      // Длина
      'feet', 'ft', 'inch', 'in', 'mm', 'cm', 'm', 'km', 'yard',
      // Площадь
      'square feet', 'sq ft', 'square inch', 'sq in', 'square meter', 'sq m',
      // Объем
      'cubic feet', 'cu ft', 'cubic inch', 'cu in', 'cubic meter', 'cu m', 'liter', 'l', 'gallon',
      // Масса
      'pound', 'lb', 'kg', 'gram', 'g', 'ounce', 'oz',
      // Температура
      'celsius', 'c', 'fahrenheit', 'f', 'kelvin', 'k',
      // Давление
      'psi', 'pa', 'bar', 'atm',
      // Скорость
      'mph', 'm/s', 'km/h', 'ft/s',
      // Поток
      'cfm', 'cfs', 'gpm', 'm3/s', 'l/s',
    ];
  }
}
