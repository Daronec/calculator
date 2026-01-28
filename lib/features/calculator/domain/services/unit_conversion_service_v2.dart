import 'package:calc/features/calculator/domain/units/unit.dart';

/// Сервис конвертации единиц измерения
/// 
/// Граница системы между UI единицами и SI единицами.
/// 
/// Правило проекта:
/// - CalculatorEngine принимает и возвращает ТОЛЬКО SI
/// - Все конвертации выполняются на границе (в UI/WM)
/// - Engine не знает о единицах измерения
/// 
/// Все расчеты в SI единицах:
/// - Длина: метры (м)
/// - Площадь: квадратные метры (м²)
/// - Объем: кубические метры (м³)
/// - Скорость: метры в секунду (м/с)
/// - Давление: Паскали (Па)
/// - Плотность: килограммы на кубический метр (кг/м³)
/// - Расход: кубические метры в секунду (м³/с)
/// - Углы: радианы (рад)
abstract interface class IUnitConversionService {
  /// Конвертировать значение в SI единицы
  /// 
  /// Принимает значение в любой единице и возвращает значение в SI.
  double toSI(double value, Unit unit);

  /// Конвертировать значение из SI единиц
  /// 
  /// Принимает значение в SI и возвращает значение в указанной единице.
  double fromSI(double siValue, Unit unit);
}

/// {@macro unit_conversion_service.class}
final class UnitConversionService implements IUnitConversionService {
  /// Конвертировать значение в SI единицы
  @override
  double toSI(double value, Unit unit) {
    switch (unit) {
      // Длина
      case Unit.meter:
        return value;
      case Unit.millimeter:
        return value / 1000.0;
      case Unit.centimeter:
        return value / 100.0;
      case Unit.kilometer:
        return value * 1000.0;
      case Unit.inch:
        return value * 0.0254;
      case Unit.foot:
        return value * 0.3048;
      case Unit.yard:
        return value * 0.9144;

      // Площадь
      case Unit.squareMeter:
        return value;
      case Unit.squareInch:
        return value * 0.00064516;
      case Unit.squareFoot:
        return value * 0.092903;

      // Объем
      case Unit.cubicMeter:
        return value;
      case Unit.cubicInch:
        return value * 0.000016387;
      case Unit.cubicFoot:
        return value * 0.0283168;
      case Unit.liter:
        return value * 0.001;
      case Unit.gallon:
        return value * 0.00378541;

      // Масса
      case Unit.kilogram:
        return value;
      case Unit.gram:
        return value * 0.001;
      case Unit.pound:
        return value * 0.453592;
      case Unit.ounce:
        return value * 0.0283495;

      // Температура
      case Unit.celsius:
        return value;
      case Unit.fahrenheit:
        return (value - 32) * 5 / 9;
      case Unit.kelvin:
        return value - 273.15;

      // Давление
      case Unit.pascal:
        return value;
      case Unit.bar:
        return value * 100000.0;
      case Unit.psi:
        return value * 6894.757293;
      case Unit.atmosphere:
        return value * 101325.0;

      // Скорость
      case Unit.metersPerSecond:
        return value;
      case Unit.kilometersPerHour:
        return value * 0.277778;
      case Unit.milesPerHour:
        return value * 0.44704;
      case Unit.feetPerSecond:
        return value * 0.3048;

      // Поток (объемный расход)
      case Unit.cubicMetersPerSecond:
        return value;
      case Unit.litersPerSecond:
        return value * 0.001;
      case Unit.gallonsPerMinute:
        return value * 0.00006309;
      case Unit.cubicFeetPerMinute:
        return value * 0.000471947;
      case Unit.cubicFeetPerSecond:
        return value * 0.0283168;

      // Углы
      case Unit.radian:
        return value;
      case Unit.degree:
        return value * (3.141592653589793 / 180.0);
    }
  }

  /// Конвертировать значение из SI единиц
  @override
  double fromSI(double siValue, Unit unit) {
    switch (unit) {
      // Длина
      case Unit.meter:
        return siValue;
      case Unit.millimeter:
        return siValue * 1000.0;
      case Unit.centimeter:
        return siValue * 100.0;
      case Unit.kilometer:
        return siValue / 1000.0;
      case Unit.inch:
        return siValue / 0.0254;
      case Unit.foot:
        return siValue / 0.3048;
      case Unit.yard:
        return siValue / 0.9144;

      // Площадь
      case Unit.squareMeter:
        return siValue;
      case Unit.squareInch:
        return siValue / 0.00064516;
      case Unit.squareFoot:
        return siValue / 0.092903;

      // Объем
      case Unit.cubicMeter:
        return siValue;
      case Unit.cubicInch:
        return siValue / 0.000016387;
      case Unit.cubicFoot:
        return siValue / 0.0283168;
      case Unit.liter:
        return siValue / 0.001;
      case Unit.gallon:
        return siValue / 0.00378541;

      // Масса
      case Unit.kilogram:
        return siValue;
      case Unit.gram:
        return siValue / 0.001;
      case Unit.pound:
        return siValue / 0.453592;
      case Unit.ounce:
        return siValue / 0.0283495;

      // Температура
      case Unit.celsius:
        return siValue;
      case Unit.fahrenheit:
        return siValue * 9 / 5 + 32;
      case Unit.kelvin:
        return siValue + 273.15;

      // Давление
      case Unit.pascal:
        return siValue;
      case Unit.bar:
        return siValue / 100000.0;
      case Unit.psi:
        return siValue / 6894.757293;
      case Unit.atmosphere:
        return siValue / 101325.0;

      // Скорость
      case Unit.metersPerSecond:
        return siValue;
      case Unit.kilometersPerHour:
        return siValue / 0.277778;
      case Unit.milesPerHour:
        return siValue / 0.44704;
      case Unit.feetPerSecond:
        return siValue / 0.3048;

      // Поток (объемный расход)
      case Unit.cubicMetersPerSecond:
        return siValue;
      case Unit.litersPerSecond:
        return siValue / 0.001;
      case Unit.gallonsPerMinute:
        return siValue / 0.00006309;
      case Unit.cubicFeetPerMinute:
        return siValue / 0.000471947;
      case Unit.cubicFeetPerSecond:
        return siValue / 0.0283168;

      // Углы
      case Unit.radian:
        return siValue;
      case Unit.degree:
        return siValue * (180.0 / 3.141592653589793);
    }
  }
}
