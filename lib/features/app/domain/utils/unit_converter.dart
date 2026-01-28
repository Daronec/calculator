import 'package:calc/features/app/domain/entities/measurement_system.dart';

/// {@template unit_converter.class}
/// Утилиты для конвертации единиц измерения.
/// {@endtemplate}
class UnitConverter {
  /// Конвертировать длину из базовых единиц (метры) в выбранную систему
  static double convertLengthFromMeters(double meters, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return meters;
      case MeasurementSystem.imperial:
        return meters * 3.28084; // метры в футы
      case MeasurementSystem.english:
        return meters * 1.09361; // метры в ярды
    }
  }

  /// Конвертировать длину в базовые единицы (метры) из выбранной системы
  static double convertLengthToMeters(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value;
      case MeasurementSystem.imperial:
        return value / 3.28084; // футы в метры
      case MeasurementSystem.english:
        return value / 1.09361; // ярды в метры
    }
  }

  /// Конвертировать температуру из Цельсия в выбранную систему
  static double convertTemperatureFromCelsius(double celsius, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return celsius;
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return celsius * 9 / 5 + 32; // Цельсий в Фаренгейт
    }
  }

  /// Конвертировать температуру в Цельсий из выбранной системы
  static double convertTemperatureToCelsius(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value;
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return (value - 32) * 5 / 9; // Фаренгейт в Цельсий
    }
  }

  /// Конвертировать объем из кубических метров в выбранную систему
  static double convertVolumeFromCubicMeters(double cubicMeters, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return cubicMeters;
      case MeasurementSystem.imperial:
        return cubicMeters * 35.3147; // кубические метры в кубические футы
      case MeasurementSystem.english:
        return cubicMeters * 1.30795; // кубические метры в кубические ярды
    }
  }

  /// Конвертировать объем в кубические метры из выбранной системы
  static double convertVolumeToCubicMeters(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value;
      case MeasurementSystem.imperial:
        return value / 35.3147; // кубические футы в кубические метры
      case MeasurementSystem.english:
        return value / 1.30795; // кубические ярды в кубические метры
    }
  }

  /// Конвертировать скорость потока воздуха из кубических метров в минуту в выбранную систему
  static double convertAirFlowFromCubicMetersPerMinute(double cubicMetersPerMinute, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return cubicMetersPerMinute;
      case MeasurementSystem.imperial:
        return cubicMetersPerMinute * 35.3147; // CMM в CFM
      case MeasurementSystem.english:
        return cubicMetersPerMinute * 1.30795; // CMM в кубические ярды в минуту
    }
  }

  /// Конвертировать скорость потока воздуха в кубические метры в минуту из выбранной системы
  static double convertAirFlowToCubicMetersPerMinute(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value;
      case MeasurementSystem.imperial:
        return value / 35.3147; // CFM в CMM
      case MeasurementSystem.english:
        return value / 1.30795; // кубические ярды в минуту в CMM
    }
  }

  /// Конвертировать скорость потока воздуха из кубических метров в час в выбранную систему
  static double convertAirFlowFromCubicMetersPerHour(double cubicMetersPerHour, MeasurementSystem system) {
    // Сначала конвертируем в м³/мин, затем в нужную систему
    final cubicMetersPerMinute = cubicMetersPerHour / 60;
    return convertAirFlowFromCubicMetersPerMinute(cubicMetersPerMinute, system);
  }

  /// Конвертировать мощность из ватт в выбранную систему
  static double convertPowerFromWatts(double watts, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return watts;
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return watts * 3.41214; // ватты в BTU/час
    }
  }

  /// Конвертировать мощность в ватты из выбранной системы
  static double convertPowerToWatts(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value;
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return value / 3.41214; // BTU/час в ватты
    }
  }

  /// Получить единицу измерения для длины
  static String getLengthUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'м';
      case MeasurementSystem.imperial:
        return 'футы';
      case MeasurementSystem.english:
        return 'ярды';
    }
  }

  /// Получить единицу измерения для температуры
  static String getTemperatureUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return '°C';
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return '°F';
    }
  }

  /// Получить единицу измерения для объема
  static String getVolumeUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'м³';
      case MeasurementSystem.imperial:
        return 'футы³';
      case MeasurementSystem.english:
        return 'ярды³';
    }
  }

  /// Получить единицу измерения для скорости потока воздуха
  static String getAirFlowUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'м³/мин';
      case MeasurementSystem.imperial:
        return 'CFM';
      case MeasurementSystem.english:
        return 'ярды³/мин';
    }
  }

  /// Получить единицу измерения для мощности
  static String getPowerUnit(MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return 'Вт';
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return 'BTU/час';
    }
  }

  /// Конвертировать напряжение из вольт в выбранную систему
  static double convertVoltageFromVolts(double volts, MeasurementSystem system) {
    // Для электрических единиц все системы используют вольты
    return volts;
  }

  /// Конвертировать напряжение в вольты из выбранной системы
  static double convertVoltageToVolts(double value, MeasurementSystem system) {
    // Для электрических единиц все системы используют вольты
    return value;
  }

  /// Конвертировать силу тока из ампер в выбранную систему
  static double convertCurrentFromAmps(double amps, MeasurementSystem system) {
    // Для электрических единиц все системы используют амперы
    return amps;
  }

  /// Конвертировать силу тока в амперы из выбранной системы
  static double convertCurrentToAmps(double value, MeasurementSystem system) {
    // Для электрических единиц все системы используют амперы
    return value;
  }

  /// Получить единицу измерения для напряжения
  static String getVoltageUnit(MeasurementSystem system) {
    // Для электрических единиц все системы используют вольты
    return 'В';
  }

  /// Получить единицу измерения для силы тока
  static String getCurrentUnit(MeasurementSystem system) {
    // Для электрических единиц все системы используют амперы
    return 'А';
  }

  /// Конвертировать мощность в BTU/час из выбранной системы
  static double convertPowerToBtuPerHour(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value * 3.41214; // ватты в BTU/час
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return value; // уже в BTU/час
    }
  }

  /// Конвертировать температуру в Фаренгейт из выбранной системы
  static double convertTemperatureToFahrenheit(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value * 9 / 5 + 32; // Цельсий в Фаренгейт
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return value; // уже в Фаренгейт
    }
  }

  /// Конвертировать длину в футы из выбранной системы
  static double convertLengthToFeet(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value * 3.28084; // метры в футы
      case MeasurementSystem.imperial:
        return value; // уже в футах
      case MeasurementSystem.english:
        return value * 3; // ярды в футы
    }
  }

  /// Конвертировать диаметр в дюймы из выбранной системы
  static double convertDiameterToInches(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value * 39.3701; // мм в дюймы
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return value; // уже в дюймах
    }
  }

  /// Конвертировать скорость в футы в минуту из выбранной системы
  static double convertVelocityToFpm(double value, MeasurementSystem system) {
    switch (system) {
      case MeasurementSystem.metric:
        return value * 196.85; // м/с в фут/мин
      case MeasurementSystem.imperial:
      case MeasurementSystem.english:
        return value; // уже в фут/мин
    }
  }
}
