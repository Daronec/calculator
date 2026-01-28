import 'package:calc/l10n/app_localizations.dart';

/// {@template calculation_category.class}
/// Категории расчетов.
/// {@endtemplate}
enum CalculationCategory {
  /// Электрические расчеты
  electrical('Электрика', '⚡', 'Расчеты электрических параметров'),

  /// Отопление и кондиционирование
  hvac('Отопление и кондиционирование', '🌡️', 'Расчеты систем отопления и кондиционирования'),

  /// Измерения с помощью телефона
  phoneMeasurements('Измерение с помощью телефона', '📱', 'Измерения с использованием датчиков телефона'),

  /// Конвертеры единиц
  converters('Конвертеры', '🔄', 'Конвертация единиц измерения'),

  /// Строительство
  construction('Строительство', '🏗️', 'Строительные расчеты для частного дома');

  /// {@macro calculation_category.class}
  const CalculationCategory(this.name, this.emoji, this.description);

  /// Название категории
  final String name;

  /// Эмодзи для категории
  final String emoji;

  /// Описание категории
  final String description;

  /// Получить локализованное название категории
  String getLocalizedName(AppLocalizations l10n) {
    switch (this) {
      case CalculationCategory.electrical:
        return l10n.electricalCategoryName;
      case CalculationCategory.hvac:
        return l10n.hvacCategoryName;
      case CalculationCategory.phoneMeasurements:
        return l10n.phoneMeasurementCategoryName;
      case CalculationCategory.converters:
        return l10n.convertersCategoryName;
      case CalculationCategory.construction:
        return l10n.constructionCategoryName;
    }
  }

  /// Получить локализованное описание категории
  String getLocalizedDescription(AppLocalizations l10n) {
    switch (this) {
      case CalculationCategory.electrical:
        return l10n.electricalCategoryDescription;
      case CalculationCategory.hvac:
        return l10n.hvacCategoryDescription;
      case CalculationCategory.phoneMeasurements:
        return l10n.phoneMeasurementCategoryDescription;
      case CalculationCategory.converters:
        return l10n.convertersCategoryDescription;
      case CalculationCategory.construction:
        return l10n.constructionCategoryDescription;
    }
  }
}
