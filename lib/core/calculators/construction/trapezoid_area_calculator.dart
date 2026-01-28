import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/length.dart';
import '../../units/quantities/area.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template trapezoid_area_calculator.class}
/// Калькулятор площади трапеции.
/// 
/// Формула: A = 0.5 × (основание1 + основание2) × высота
/// {@endtemplate}
class TrapezoidAreaCalculator implements Calculator {
  static const _base1 = FieldId('base1');
  static const _base2 = FieldId('base2');
  static const _height = FieldId('height');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Площадь трапеции',
        fields: [
          Field(
            id: _base1,
            label: 'Основание 1',
            quantity: Quantity.length,
            defaultUnit: LengthUnits.meter,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _base2,
            label: 'Основание 2',
            quantity: Quantity.length,
            defaultUnit: LengthUnits.meter,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _height,
            label: 'Высота',
            quantity: Quantity.length,
            defaultUnit: LengthUnits.meter,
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
    // Получаем значения в базовых единицах (м)
    final base1 = input[_base1]!.inBase;
    final base2 = input[_base2]!.inBase;
    final height = input[_height]!.inBase;

    // Формула: A = 0.5 × (основание1 + основание2) × высота
    final area = 0.5 * (base1 + base2) * height; // м²

    return [
      CalculationResult(
        label: 'Площадь',
        value: UnitValue(
          area,
          AreaUnits.squareMeter,
        ),
      ),
    ];
  }
}
