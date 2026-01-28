import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/area.dart';
import '../../units/quantities/flow_rate.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template attic_ventilation_calculator.class}
/// Калькулятор вентиляции чердака.
/// 
/// Формула: CFM = Площадь чердака × 0.7
/// где:
/// - Площадь чердака — в квадратных футах
/// - CFM — кубические футы в минуту
/// {@endtemplate}
class AtticVentilationCalculator implements Calculator {
  static const _atticArea = FieldId('attic_area');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Вентиляция чердака',
        fields: [
          Field(
            id: _atticArea,
            label: 'Площадь чердака',
            quantity: Quantity.area,
            defaultUnit: AreaUnits.squareFoot,
            validators: [
              Validators.positive(),
            ],
          ),
        ],
      );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем площадь в базовых единицах (м²)
    final atticAreaM2 = input[_atticArea]!.inBase;

    // Конвертируем м² в фут² (1 м² = 10.764 фут²)
    final atticAreaFt2 = atticAreaM2 * 10.764;

    // Формула: CFM = Площадь чердака (фут²) × 0.7
    final cfm = atticAreaFt2 * 0.7;

    // Результат в CFM (кубические футы в минуту)
    // Конвертируем CFM в базовую единицу (м³/с) для хранения
    // 1 CFM = 1 фут³/мин = 0.000471947 м³/с
    final flowRateM3s = cfm * 0.000471947;

    return [
      CalculationResult(
        label: 'Требуемый расход воздуха',
        value: UnitValue(
          flowRateM3s,
          FlowRateUnits.cubicFootPerMinute,
        ),
      ),
    ];
  }
}
