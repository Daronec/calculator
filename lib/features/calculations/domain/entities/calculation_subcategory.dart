import 'package:calc/core/calculators/calculator.dart';
import 'package:calc/core/calculators/calculator_registry.dart';
import 'package:calc/features/calculations/domain/converters/converter_config.dart';
import 'package:calc/features/calculations/domain/converters/converters_registry.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'calculation_category.dart';

/// {@template calculation_subcategory.class}
/// Подкатегории расчетов.
/// {@endtemplate}
enum CalculationSubcategory {
  /// Электрические расчеты
  electricalCalculations('Электрические расчеты', '⚡'),

  /// Отопление и кондиционирование - Кондиционирование
  /// Размер вытяжного вентилятора по оборудованию
  hvacExhaustFanByFixtures('Размер вытяжного вентилятора по оборудованию', '🌪️'),
  /// Размер вытяжного вентилятора по размеру помещения
  hvacExhaustFanByRoomSize('Размер вытяжного вентилятора по размеру помещения', '🌪️'),
  /// Вентилятор для всего дома
  hvacWholeHouseFan('Вентилятор для всего дома', '🏠'),

  /// Отопление и кондиционирование - Общий
  /// Поток воздуха
  hvacAirFlow('Поток воздуха', '💨'),
  /// Вентиляция чердака
  hvacAtticVentilation('Вентиляция чердака', '🏠'),
  /// Оценщик отопления
  hvacHeatingEstimator('Оценщик отопления', '🔥'),

  /// Измерение с помощью телефона - Общий
  /// Оценка высоты
  phoneHeightEstimate('Оценка высоты', '📏'),
  /// Уклон и наклон
  phoneGradeSlope('Уклон и наклон', '📐'),
  /// Треугольник - уровень
  phoneTriangleLevel('Треугольник - уровень', '📐'),
  /// Треугольник - неровный
  phoneTriangleUneven('Треугольник - неровный', '📐'),

  /// Измерение с помощью телефона - Уровни
  /// Горизонтальный уровень и смещение
  phoneHorizontalLevel('Горизонтальный уровень и смещение', '📏'),
  /// Вертикальный уровень и смещение
  phoneVerticalLevel('Вертикальный уровень и смещение', '📏'),

  /// Конвертеры
  /// Объём
  converterVolume('Объём', '📦'),
  /// Давление воздуха
  converterAirPressure('Давление воздуха', '🌬️'),
  /// Плотность
  converterDensity('Плотность', '⚖️'),
  /// Электрический ток
  converterElectricalCurrent('Электрический ток', '⚡'),
  /// Электрическая мощность
  converterElectricalPower('Электрическая мощность', '⚡'),
  /// Электрическое напряжение
  converterElectricalVoltage('Электрическое напряжение', '⚡'),
  /// Скорость потока
  converterFlowRate('Скорость потока', '💧'),
  /// Жидкость
  converterFluid('Жидкость', '💧'),
  /// Длина
  converterLength('Длина', '📏'),
  /// Механическая мощность
  converterMechanicalPower('Механическая мощность', '⚙️'),
  /// Момент
  converterMoment('Момент', '⚙️'),
  /// Давление
  converterPressure('Давление', '🌬️'),
  /// Температура
  converterTemperature('Температура', '🌡️'),
  /// Крутящий момент
  converterTorque('Крутящий момент', '⚙️'),
  /// Вес
  converterWeight('Вес', '⚖️'),
  /// Вес жидкостей
  converterWeightOfLiquids('Вес жидкостей', '💧'),

  /// Строительные расчеты - Геометрия
  /// Площадь прямоугольника
  constructionRectangleArea('Площадь прямоугольника', '📐'),
  /// Площадь треугольника
  constructionTriangleArea('Площадь треугольника', '📐'),
  /// Площадь трапеции
  constructionTrapezoidArea('Площадь трапеции', '📐'),

  /// Строительные расчеты - Объемы
  /// Объем параллелепипеда
  constructionVolumeBox('Объем параллелепипеда', '📦'),
  /// Объем цилиндра
  constructionVolumeCylinder('Объем цилиндра', '📦'),

  /// Строительные расчеты - Уклоны и уровни
  /// Уклон в процентах
  constructionSlopePercent('Уклон в процентах', '📊'),
  /// Расчет превышений
  constructionElevation('Расчет превышений', '📏'),

  /// Строительные расчеты - Кровля
  /// Длина стропил
  constructionRafterLength('Длина стропил', '🏠'),
  /// Площадь кровли (односкатная)
  constructionRoofAreaSingle('Площадь кровли (односкатная)', '🏠'),
  /// Площадь кровли (двускатная)
  constructionRoofAreaDouble('Площадь кровли (двускатная)', '🏠'),

  /// Строительные расчеты - Материалы
  /// Бетон для фундамента
  constructionConcreteFoundation('Бетон для фундамента', '🏗️'),
  /// Количество кирпича/блоков
  constructionBrickCount('Количество кирпича/блоков', '🧱'),
  /// Количество мешков цемента
  constructionCementBags('Количество мешков цемента', '🏗️');

  /// {@macro calculation_subcategory.class}
  const CalculationSubcategory(this.name, this.emoji);

  /// Название подкатегории
  final String name;

  /// Эмодзи для подкатегории
  final String emoji;

  /// Получить локализованное название подкатегории
  String getLocalizedName(AppLocalizations l10n) {
    switch (this) {
      // Электрические расчеты
      case CalculationSubcategory.electricalCalculations:
        return l10n.electricalCalculationsSubcategoryName;
      
      // Отопление и кондиционирование
      case CalculationSubcategory.hvacExhaustFanByFixtures:
        return l10n.hvacExhaustFanByFixturesSubcategoryName;
      case CalculationSubcategory.hvacExhaustFanByRoomSize:
        return l10n.hvacExhaustFanByRoomSizeSubcategoryName;
      case CalculationSubcategory.hvacWholeHouseFan:
        return l10n.hvacWholeHouseFanSubcategoryName;
      case CalculationSubcategory.hvacAirFlow:
        return l10n.hvacAirFlowSubcategoryName;
      case CalculationSubcategory.hvacAtticVentilation:
        return l10n.hvacAtticVentilationSubcategoryName;
      case CalculationSubcategory.hvacHeatingEstimator:
        return l10n.hvacHeatingEstimatorSubcategoryName;
      
      // Измерение с помощью телефона
      case CalculationSubcategory.phoneHeightEstimate:
        return l10n.phoneHeightEstimateSubcategoryName;
      case CalculationSubcategory.phoneGradeSlope:
        return l10n.phoneGradeSlopeSubcategoryName;
      case CalculationSubcategory.phoneTriangleLevel:
        return l10n.phoneTriangleLevelSubcategoryName;
      case CalculationSubcategory.phoneTriangleUneven:
        return l10n.phoneTriangleUnevenSubcategoryName;
      case CalculationSubcategory.phoneHorizontalLevel:
        return l10n.phoneHorizontalLevelSubcategoryName;
      case CalculationSubcategory.phoneVerticalLevel:
        return l10n.phoneVerticalLevelSubcategoryName;
      
      // Конвертеры
      case CalculationSubcategory.converterVolume:
        return l10n.converterVolumeTitle;
      case CalculationSubcategory.converterAirPressure:
        return l10n.converterAirPressureSubcategoryName;
      case CalculationSubcategory.converterDensity:
        return l10n.converterDensitySubcategoryName;
      case CalculationSubcategory.converterElectricalCurrent:
        return l10n.converterElectricalCurrentSubcategoryName;
      case CalculationSubcategory.converterElectricalPower:
        return l10n.converterElectricalPowerSubcategoryName;
      case CalculationSubcategory.converterElectricalVoltage:
        return l10n.converterElectricalVoltageSubcategoryName;
      case CalculationSubcategory.converterFlowRate:
        return l10n.converterFlowRateSubcategoryName;
      case CalculationSubcategory.converterFluid:
        return l10n.converterFluidSubcategoryName;
      case CalculationSubcategory.converterLength:
        return l10n.converterLengthSubcategoryName;
      case CalculationSubcategory.converterMechanicalPower:
        return l10n.converterMechanicalPowerSubcategoryName;
      case CalculationSubcategory.converterMoment:
        return l10n.converterMomentSubcategoryName;
      case CalculationSubcategory.converterPressure:
        return l10n.converterPressureSubcategoryName;
      case CalculationSubcategory.converterTemperature:
        return l10n.converterTemperatureSubcategoryName;
      case CalculationSubcategory.converterTorque:
        return l10n.converterTorqueSubcategoryName;
      case CalculationSubcategory.converterWeight:
        return l10n.converterWeightSubcategoryName;
      case CalculationSubcategory.converterWeightOfLiquids:
        return l10n.converterWeightOfLiquidsSubcategoryName;
      
      // Строительные расчеты
      case CalculationSubcategory.constructionRectangleArea:
        return l10n.constructionRectangleAreaSubcategoryName;
      case CalculationSubcategory.constructionTriangleArea:
        return l10n.constructionTriangleAreaSubcategoryName;
      case CalculationSubcategory.constructionTrapezoidArea:
        return l10n.constructionTrapezoidAreaSubcategoryName;
      case CalculationSubcategory.constructionVolumeBox:
        return l10n.constructionVolumeBoxSubcategoryName;
      case CalculationSubcategory.constructionVolumeCylinder:
        return l10n.constructionVolumeCylinderSubcategoryName;
      case CalculationSubcategory.constructionSlopePercent:
        return l10n.constructionSlopePercentSubcategoryName;
      case CalculationSubcategory.constructionElevation:
        return l10n.constructionElevationSubcategoryName;
      case CalculationSubcategory.constructionRafterLength:
        return l10n.constructionRafterLengthSubcategoryName;
      case CalculationSubcategory.constructionRoofAreaSingle:
        return l10n.constructionRoofAreaSingleSubcategoryName;
      case CalculationSubcategory.constructionRoofAreaDouble:
        return l10n.constructionRoofAreaDoubleSubcategoryName;
      case CalculationSubcategory.constructionConcreteFoundation:
        return l10n.constructionConcreteFoundationSubcategoryName;
      case CalculationSubcategory.constructionBrickCount:
        return l10n.constructionBrickCountSubcategoryName;
      case CalculationSubcategory.constructionCementBags:
        return l10n.constructionCementBagsSubcategoryName;
    }
  }

  /// Маппинг подкатегорий на ID калькуляторов
  /// 
  /// Ключ: CalculationSubcategory
  /// Значение: ID калькулятора в CalculatorRegistry
  static const Map<CalculationSubcategory, String> _calculatorIdMap = {
    // Электрические расчеты
    CalculationSubcategory.electricalCalculations: 'electrical',
    
    // HVAC калькуляторы
    CalculationSubcategory.hvacAirFlow: 'hvac_air_flow',
    CalculationSubcategory.hvacExhaustFanByFixtures: 'hvac_fan_selection',
    CalculationSubcategory.hvacExhaustFanByRoomSize: 'hvac_fan_selection',
    CalculationSubcategory.hvacWholeHouseFan: 'hvac_fan_selection',
    CalculationSubcategory.hvacAtticVentilation: 'hvac_attic_ventilation',
    CalculationSubcategory.hvacHeatingEstimator: 'hvac_heating_estimator',
    
    // Construction калькуляторы
    CalculationSubcategory.constructionRectangleArea: 'construction_rectangle_area',
    CalculationSubcategory.constructionTriangleArea: 'construction_triangle_area',
    CalculationSubcategory.constructionTrapezoidArea: 'construction_trapezoid_area',
    CalculationSubcategory.constructionVolumeBox: 'construction_box_volume',
    CalculationSubcategory.constructionVolumeCylinder: 'construction_cylinder_volume',
    CalculationSubcategory.constructionSlopePercent: 'construction_slope_percent',
    CalculationSubcategory.constructionElevation: 'construction_elevation',
    CalculationSubcategory.constructionRafterLength: 'construction_rafter_length',
    CalculationSubcategory.constructionRoofAreaSingle: 'construction_roof_area_single',
    CalculationSubcategory.constructionRoofAreaDouble: 'construction_roof_area_double',
    CalculationSubcategory.constructionConcreteFoundation: 'construction_concrete_foundation',
    CalculationSubcategory.constructionBrickCount: 'construction_brick_count',
    CalculationSubcategory.constructionCementBags: 'construction_cement_bags',
  };

  /// Маппинг подкатегорий конвертеров на ID конвертеров
  /// 
  /// Ключ: CalculationSubcategory (конвертер)
  /// Значение: ID конвертера в ConvertersRegistry
  static const Map<CalculationSubcategory, String> _converterIdMap = {
    // Конвертеры (реализованные)
    CalculationSubcategory.converterVolume: 'volume',
    CalculationSubcategory.converterTemperature: 'temperature',
    CalculationSubcategory.converterPressure: 'pressure',
    CalculationSubcategory.converterLength: 'length',
    CalculationSubcategory.converterWeight: 'weight',
    CalculationSubcategory.converterFlowRate: 'flowRate',
    CalculationSubcategory.converterDensity: 'density',
    CalculationSubcategory.converterTorque: 'torque',
    CalculationSubcategory.converterMoment: 'moment',
    CalculationSubcategory.converterMechanicalPower: 'mechanicalPower',
    CalculationSubcategory.converterElectricalCurrent: 'electricalCurrent',
    CalculationSubcategory.converterElectricalVoltage: 'electricalVoltage',
    CalculationSubcategory.converterElectricalPower: 'electricalPower',
    CalculationSubcategory.converterWeightOfLiquids: 'weightOfLiquids',
    CalculationSubcategory.converterFluid: 'fluid',
    // converterAirPressure использует тот же конвертер что и pressure
    CalculationSubcategory.converterAirPressure: 'pressure',
  };

  /// Получить ID калькулятора для подкатегории
  /// 
  /// Возвращает null, если калькулятор еще не реализован.
  String? get calculatorId => _calculatorIdMap[this];

  /// Получить калькулятор для подкатегории
  /// 
  /// Возвращает null, если калькулятор не найден в реестре.
  Calculator? get calculator {
    final id = calculatorId;
    if (id == null) return null;
    final descriptor = CalculatorRegistry.findById(id);
    return descriptor?.calculator;
  }

  /// Получить ID конвертера для подкатегории
  /// 
  /// Возвращает null, если конвертер еще не реализован.
  String? get converterId => _converterIdMap[this];

  /// Получить конфигурацию конвертера для подкатегории
  /// 
  /// Возвращает null, если конвертер не найден в реестре.
  ConverterConfig? get converterConfig {
    final id = converterId;
    if (id == null) return null;
    return ConvertersRegistry.findById(id);
  }

  /// Получить подкатегории для категории
  static List<CalculationSubcategory> getSubcategoriesForCategory(CalculationCategory category) {
    switch (category) {
      case CalculationCategory.electrical:
        return [
          CalculationSubcategory.electricalCalculations,
        ];
      case CalculationCategory.hvac:
        return [
          CalculationSubcategory.hvacExhaustFanByFixtures,
          CalculationSubcategory.hvacExhaustFanByRoomSize,
          CalculationSubcategory.hvacWholeHouseFan,
          CalculationSubcategory.hvacAirFlow,
          CalculationSubcategory.hvacAtticVentilation,
          CalculationSubcategory.hvacHeatingEstimator,
        ];
      case CalculationCategory.phoneMeasurements:
        return [
          CalculationSubcategory.phoneHeightEstimate,
          CalculationSubcategory.phoneGradeSlope,
          CalculationSubcategory.phoneTriangleLevel,
          CalculationSubcategory.phoneTriangleUneven,
          CalculationSubcategory.phoneHorizontalLevel,
          CalculationSubcategory.phoneVerticalLevel,
        ];
      case CalculationCategory.converters:
        return [
          // Реализованные конвертеры (сначала)
          CalculationSubcategory.converterVolume,
          CalculationSubcategory.converterTemperature,
          CalculationSubcategory.converterPressure,
          CalculationSubcategory.converterLength,
          CalculationSubcategory.converterWeight,
          CalculationSubcategory.converterFlowRate,
          CalculationSubcategory.converterDensity,
          CalculationSubcategory.converterTorque,
          CalculationSubcategory.converterMoment,
          CalculationSubcategory.converterMechanicalPower,
          CalculationSubcategory.converterElectricalCurrent,
          CalculationSubcategory.converterElectricalVoltage,
          CalculationSubcategory.converterElectricalPower,
          CalculationSubcategory.converterWeightOfLiquids,
          CalculationSubcategory.converterFluid,
          CalculationSubcategory.converterAirPressure, // использует pressure
        ];
      case CalculationCategory.construction:
        return [
          CalculationSubcategory.constructionRectangleArea,
          CalculationSubcategory.constructionTriangleArea,
          CalculationSubcategory.constructionTrapezoidArea,
          CalculationSubcategory.constructionVolumeBox,
          CalculationSubcategory.constructionVolumeCylinder,
          CalculationSubcategory.constructionSlopePercent,
          CalculationSubcategory.constructionElevation,
          CalculationSubcategory.constructionRafterLength,
          CalculationSubcategory.constructionRoofAreaSingle,
          CalculationSubcategory.constructionRoofAreaDouble,
          CalculationSubcategory.constructionConcreteFoundation,
          CalculationSubcategory.constructionBrickCount,
          CalculationSubcategory.constructionCementBags,
        ];
    }
  }
}
