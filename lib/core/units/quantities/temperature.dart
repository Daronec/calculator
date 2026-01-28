import '../temperature_unit.dart';

/// {@template temperature_units.class}
/// Единицы измерения температуры.
/// 
/// Базовая единица: Кельвин (K).
/// {@endtemplate}
class TemperatureUnits {
  /// Цельсий
  static const celsius = TemperatureUnit(
    id: 'celsius',
    symbol: '°C',
    toKelvin: _celsiusToKelvin,
    fromKelvin: _kelvinToCelsius,
  );

  /// Фаренгейт
  static const fahrenheit = TemperatureUnit(
    id: 'fahrenheit',
    symbol: '°F',
    toKelvin: _fahrenheitToKelvin,
    fromKelvin: _kelvinToFahrenheit,
  );

  /// Кельвин (базовая единица)
  static const kelvin = TemperatureUnit(
    id: 'kelvin',
    symbol: 'K',
    toKelvin: _identity,
    fromKelvin: _identity,
  );

  /// Все единицы температуры
  static const all = [
    celsius,
    fahrenheit,
    kelvin,
  ];

  // Вспомогательные функции конвертации

  static double _identity(double value) => value;

  static double _celsiusToKelvin(double celsius) => celsius + 273.15;

  static double _kelvinToCelsius(double kelvin) => kelvin - 273.15;

  static double _fahrenheitToKelvin(double fahrenheit) {
    return (fahrenheit - 32) * 5 / 9 + 273.15;
  }

  static double _kelvinToFahrenheit(double kelvin) {
    return (kelvin - 273.15) * 9 / 5 + 32;
  }
}

