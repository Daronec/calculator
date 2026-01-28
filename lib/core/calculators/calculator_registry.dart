import 'calculator_category.dart';
import 'calculator_descriptor.dart';
import 'construction/brick_count_calculator.dart';
import 'construction/cement_bags_calculator.dart';
import 'construction/concrete_foundation_calculator.dart';
import 'construction/box_volume_calculator.dart';
import 'construction/cylinder_volume_calculator.dart';
import 'construction/elevation_calculator.dart';
import 'construction/rafter_length_calculator.dart';
import 'construction/rectangle_area_calculator.dart';
import 'construction/roof_area_double_calculator.dart';
import 'construction/roof_area_single_calculator.dart';
import 'construction/slope_percent_calculator.dart';
import 'construction/trapezoid_area_calculator.dart';
import 'construction/triangle_area_calculator.dart';
import 'electrical/electrical_calculator.dart';
import 'hvac/air_flow_calculator.dart';
import 'hvac/attic_ventilation_calculator.dart';
import 'hvac/fan_selection_calculator.dart';
import 'hvac/heating_estimator_calculator.dart';

/// {@template calculator_registry.class}
/// Реестр всех калькуляторов.
/// 
/// Единый источник правды для:
/// - навигации
/// - категорий
/// - поиска
/// - монетизации
/// 
/// Все калькуляторы регистрируются здесь.
/// {@endtemplate}
class CalculatorRegistry {
  /// Список всех калькуляторов
  static final List<CalculatorDescriptor> all = [
    // Электрические калькуляторы
    CalculatorDescriptor(
      id: 'electrical',
      title: 'Электрические расчеты',
      category: CalculatorCategory.electrical,
      calculator: ElectricalCalculator(),
    ),
    // HVAC калькуляторы
    CalculatorDescriptor(
      id: 'hvac_air_flow',
      title: 'Расход воздуха',
      category: CalculatorCategory.hvac,
      calculator: AirFlowCalculator(),
    ),
    CalculatorDescriptor(
      id: 'hvac_fan_selection',
      title: 'Подбор вентилятора',
      category: CalculatorCategory.hvac,
      calculator: FanSelectionCalculator(),
    ),
    CalculatorDescriptor(
      id: 'hvac_attic_ventilation',
      title: 'Вентиляция чердака',
      category: CalculatorCategory.hvac,
      calculator: AtticVentilationCalculator(),
    ),
    CalculatorDescriptor(
      id: 'hvac_heating_estimator',
      title: 'Оценщик отопления',
      category: CalculatorCategory.hvac,
      calculator: HeatingEstimatorCalculator(),
    ),
    // Construction калькуляторы
    CalculatorDescriptor(
      id: 'construction_rectangle_area',
      title: 'Площадь прямоугольника',
      category: CalculatorCategory.construction,
      calculator: RectangleAreaCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_triangle_area',
      title: 'Площадь треугольника',
      category: CalculatorCategory.construction,
      calculator: TriangleAreaCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_box_volume',
      title: 'Объем параллелепипеда',
      category: CalculatorCategory.construction,
      calculator: BoxVolumeCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_cylinder_volume',
      title: 'Объем цилиндра',
      category: CalculatorCategory.construction,
      calculator: CylinderVolumeCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_trapezoid_area',
      title: 'Площадь трапеции',
      category: CalculatorCategory.construction,
      calculator: TrapezoidAreaCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_slope_percent',
      title: 'Уклон в процентах',
      category: CalculatorCategory.construction,
      calculator: SlopePercentCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_elevation',
      title: 'Расчет превышений',
      category: CalculatorCategory.construction,
      calculator: ElevationCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_rafter_length',
      title: 'Длина стропил',
      category: CalculatorCategory.construction,
      calculator: RafterLengthCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_roof_area_single',
      title: 'Площадь кровли (односкатная)',
      category: CalculatorCategory.construction,
      calculator: RoofAreaSingleCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_roof_area_double',
      title: 'Площадь кровли (двускатная)',
      category: CalculatorCategory.construction,
      calculator: RoofAreaDoubleCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_concrete_foundation',
      title: 'Бетон для фундамента',
      category: CalculatorCategory.construction,
      calculator: ConcreteFoundationCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_brick_count',
      title: 'Количество кирпича/блоков',
      category: CalculatorCategory.construction,
      calculator: BrickCountCalculator(),
    ),
    CalculatorDescriptor(
      id: 'construction_cement_bags',
      title: 'Количество мешков цемента',
      category: CalculatorCategory.construction,
      calculator: CementBagsCalculator(),
    ),
  ];

  /// Получить калькуляторы по категории
  static List<CalculatorDescriptor> byCategory(
    CalculatorCategory category,
  ) {
    return all.where((descriptor) => descriptor.category == category).toList();
  }

  /// Найти калькулятор по ID
  static CalculatorDescriptor? findById(String id) {
    try {
      return all.firstWhere((descriptor) => descriptor.id == id);
    } catch (e) {
      return null;
    }
  }
}

