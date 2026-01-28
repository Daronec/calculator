import 'package:calc/features/app/domain/entities/measurement_system.dart';
import 'package:calc/features/calculations/domain/entities/converter_unit.dart';

/// {@template measurement_unit_helper.class}
/// Вспомогательный класс для выбора единиц измерения по умолчанию
/// на основе системы единиц измерения.
/// {@endtemplate}
class MeasurementUnitHelper {
  /// Получить единицу измерения длины по умолчанию для системы
  static ConverterUnit getDefaultLengthUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return const ConverterUnit(id: 'm', name: 'Метр', symbol: 'м', factor: 1.0);
      case MeasurementSystem.imperial:
        return const ConverterUnit(id: 'ft', name: 'Фут', symbol: 'фут', factor: 0.3048);
      case MeasurementSystem.english:
        return const ConverterUnit(id: 'yd', name: 'Ярд', symbol: 'ярд', factor: 0.9144);
    }
  }

  /// Получить единицу измерения площади по умолчанию для системы
  static ConverterUnit getDefaultAreaUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return const ConverterUnit(id: 'm2', name: 'Квадратный метр', symbol: 'м²', factor: 1.0);
      case MeasurementSystem.imperial:
        return const ConverterUnit(id: 'ft2', name: 'Квадратный фут', symbol: 'фут²', factor: 0.092903);
      case MeasurementSystem.english:
        return const ConverterUnit(id: 'yd2', name: 'Квадратный ярд', symbol: 'ярд²', factor: 0.836127);
    }
  }

  /// Получить единицу измерения объема по умолчанию для системы
  static ConverterUnit getDefaultVolumeUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return const ConverterUnit(id: 'm3', name: 'Кубический метр', symbol: 'м³', factor: 1.0);
      case MeasurementSystem.imperial:
        return const ConverterUnit(id: 'ft3', name: 'Кубический фут', symbol: 'фут³', factor: 0.028316846592);
      case MeasurementSystem.english:
        return const ConverterUnit(id: 'yd3', name: 'Кубический ярд', symbol: 'ярд³', factor: 0.764554857984);
    }
  }
}

