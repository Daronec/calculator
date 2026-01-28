import 'package:calc/l10n/app_localizations.dart';

/// {@template measurement_system.class}
/// Системы единиц измерения.
/// {@endtemplate}
enum MeasurementSystem {
  /// Метрическая система (СИ)
  metric(
    name: 'Метрическая',
    description: 'Метры, килограммы, литры',
    symbol: 'м',
  ),

  /// Имперская система
  imperial(
    name: 'Имперская',
    description: 'Футы, фунты, галлоны',
    symbol: 'ft',
  ),

  /// Английская система
  english(
    name: 'Английская',
    description: 'Ярды, стоуны, пинты',
    symbol: 'yd',
  );

  /// {@macro measurement_system.class}
  const MeasurementSystem({
    required this.name,
    required this.description,
    required this.symbol,
  });

  /// Название системы
  final String name;

  /// Описание системы
  final String description;

  /// Символ системы
  final String symbol;

  /// Получить единицы измерения для длины
  String getLengthUnit() {
    switch (this) {
      case MeasurementSystem.metric:
        return 'м';
      case MeasurementSystem.imperial:
        return 'футы';
      case MeasurementSystem.english:
        return 'ярды';
    }
  }

  /// Получить единицы измерения для площади
  String getAreaUnit() {
    switch (this) {
      case MeasurementSystem.metric:
        return 'м²';
      case MeasurementSystem.imperial:
        return 'кв. футы';
      case MeasurementSystem.english:
        return 'кв. ярды';
    }
  }

  /// Получить единицы измерения для объема
  String getVolumeUnit() {
    switch (this) {
      case MeasurementSystem.metric:
        return 'л';
      case MeasurementSystem.imperial:
        return 'галлоны';
      case MeasurementSystem.english:
        return 'пинты';
    }
  }

  /// Получить единицы измерения для веса
  String getWeightUnit() {
    switch (this) {
      case MeasurementSystem.metric:
        return 'кг';
      case MeasurementSystem.imperial:
        return 'фунты';
      case MeasurementSystem.english:
        return 'стоуны';
    }
  }

  /// Получить единицы измерения для температуры
  String getTemperatureUnit() {
    switch (this) {
      case MeasurementSystem.metric:
        return '°C';
      case MeasurementSystem.imperial:
        return '°F';
      case MeasurementSystem.english:
        return '°F';
    }
  }

  /// Получить локализованное название системы
  String getLocalizedName(AppLocalizations l10n) {
    switch (this) {
      case MeasurementSystem.metric:
        return l10n.metricSystemName;
      case MeasurementSystem.imperial:
        return l10n.imperialSystemName;
      case MeasurementSystem.english:
        return l10n.englishSystemName;
    }
  }

  /// Получить локализованное описание системы
  String getLocalizedDescription(AppLocalizations l10n) {
    switch (this) {
      case MeasurementSystem.metric:
        return l10n.metricSystemDescription;
      case MeasurementSystem.imperial:
        return l10n.imperialSystemDescription;
      case MeasurementSystem.english:
        return l10n.englishSystemDescription;
    }
  }
}
