import 'quantity.dart';
import 'unit.dart';

/// {@template temperature_unit.class}
/// Единица измерения температуры.
/// 
/// Температура не является линейной шкалой, поэтому требует
/// специальных функций конвертации вместо простого коэффициента.
/// {@endtemplate}
class TemperatureUnit extends Unit {
  /// Функция конвертации в Кельвин (базовая единица)
  final double Function(double) toKelvin;

  /// Функция конвертации из Кельвина
  final double Function(double) fromKelvin;

  /// {@macro temperature_unit.class}
  const TemperatureUnit({
    required super.id,
    required super.symbol,
    required this.toKelvin,
    required this.fromKelvin,
  }) : super(
          quantity: Quantity.temperature,
          toBase: 1.0, // Не используется для температуры
        );

  /// Конвертирует значение в Кельвин
  double convertToKelvin(double value) => toKelvin(value);

  /// Конвертирует значение из Кельвина
  double convertFromKelvin(double kelvin) => fromKelvin(kelvin);
}

