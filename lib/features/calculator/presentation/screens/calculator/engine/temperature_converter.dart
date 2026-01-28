import 'package:calc/core/units/temperature_unit.dart';

/// {@template temperature_converter.class}
/// Конвертер температуры.
///
/// Температура требует специальной обработки, так как это НЕ линейная шкала.
/// Используется offset, а не multiplier.
///
/// ❗ ВАЖНО: НИКАКИХ multiplier для температуры.
/// {@endtemplate}
class TemperatureConverter {
  /// Конвертировать значение температуры между единицами
  /// 
  /// Использует Кельвин как промежуточную единицу для конвертации.
  static double convert(
    double value,
    TemperatureUnit from,
    TemperatureUnit to,
  ) {
    // Если единицы одинаковые, возвращаем значение без изменений
    if (from == to) {
      return value;
    }

    // Конвертируем в Кельвин (базовая единица для температуры)
    final kelvin = from.convertToKelvin(value);

    // Конвертируем из Кельвина в целевую единицу
    return to.convertFromKelvin(kelvin);
  }
}
