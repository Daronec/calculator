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

/// {@template triangle_area_calculator.class}
/// Калькулятор площади треугольника.
/// 
/// Формула: A = 0.5 × основание × высота
/// {@endtemplate}
class TriangleAreaCalculator implements Calculator {
  static const _base = FieldId('base');
  static const _height = FieldId('height');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Площадь треугольника',
        fields: [
          Field(
            id: _base,
            label: 'Основание',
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
    final base = input[_base]!.inBase;
    final height = input[_height]!.inBase;

    // Формула: A = 0.5 × основание × высота
    final area = 0.5 * base * height; // м²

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
