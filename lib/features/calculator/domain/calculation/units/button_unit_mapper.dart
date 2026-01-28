import 'package:calc/core/units/quantities/flow_rate.dart';
import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/pressure.dart';
import 'package:calc/core/units/quantities/temperature.dart';
import 'package:calc/core/units/quantities/volume.dart';
import 'package:calc/core/units/quantities/weight.dart';
import 'package:calc/core/units/unit.dart';

/// {@template button_unit_mapper.class}
/// Маппинг текста кнопок на объекты Unit.
///
/// Используется для преобразования текста кнопки (например, "gallons") в объект Unit.
/// Это **единственное место**, где определяется соответствие текста кнопки и единицы измерения.
/// {@endtemplate}
class ButtonUnitMapper {
  /// Маппинг текста кнопки на Unit
  static final Map<String, Unit> _unitMap = {
    // Объем
    'gallons': VolumeUnits.gallon,
    'gallon': VolumeUnits.gallon,
    'liters': VolumeUnits.liter,
    'litres': VolumeUnits.liter,
    'liter': VolumeUnits.liter,
    'l': VolumeUnits.liter,

    // Длина
    'feet': LengthUnits.foot,
    'ft': LengthUnits.foot,
    'inch': LengthUnits.inch,
    'in': LengthUnits.inch,
    'mm': LengthUnits.millimeter,
    'cm': LengthUnits.centimeter,
    'm': LengthUnits.meter,
    'km': LengthUnits.kilometer,

    // Масса
    'lbs': WeightUnits.pound,
    'lb': WeightUnits.pound,
    'pound': WeightUnits.pound,
    'kg': WeightUnits.kilogram,
    'g': WeightUnits.gram,
    'gram': WeightUnits.gram,

    // Температура
    '°c': TemperatureUnits.celsius,
    'c': TemperatureUnits.celsius,
    'celsius': TemperatureUnits.celsius,
    '°f': TemperatureUnits.fahrenheit,
    'f': TemperatureUnits.fahrenheit,
    'fahrenheit': TemperatureUnits.fahrenheit,
    'k': TemperatureUnits.kelvin,
    'kelvin': TemperatureUnits.kelvin,

    // Поток
    'gpm': FlowRateUnits.gallonPerMinute,
    'l/s': FlowRateUnits.literPerSecond,
    'lps': FlowRateUnits.literPerSecond,
    'cfm': FlowRateUnits.cubicFootPerMinute,
    'cfs': FlowRateUnits.cubicFootPerSecond,

    // Давление
    'psi': PressureUnits.psi,
    'pa': PressureUnits.pascal,
    'bar': PressureUnits.bar,
  };

  /// Получить Unit по тексту кнопки
  ///
  /// Возвращает null, если единица не найдена.
  static Unit? getUnitByText(String text) {
    return _unitMap[text.toLowerCase()];
  }

  /// Проверить, является ли текст единицей измерения
  static bool isUnitText(String text) {
    return _unitMap.containsKey(text.toLowerCase());
  }
}

