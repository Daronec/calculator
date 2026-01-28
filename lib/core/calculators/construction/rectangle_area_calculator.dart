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

/// {@template rectangle_area_calculator.class}
/// Калькулятор площади прямоугольника.
/// 
/// Формула: A = длина × ширина
/// {@endtemplate}
class RectangleAreaCalculator implements Calculator {
  static const _length = FieldId('length');
  static const _width = FieldId('width');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Площадь прямоугольника',
        fields: [
          Field(
            id: _length,
            label: 'Длина',
            quantity: Quantity.length,
            defaultUnit: LengthUnits.meter,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _width,
            label: 'Ширина',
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
    final length = input[_length]!.inBase;
    final width = input[_width]!.inBase;

    // Формула: A = длина × ширина
    final area = length * width; // м²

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
