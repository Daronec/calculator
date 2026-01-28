import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/length.dart';
import '../../units/quantities/volume.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template box_volume_calculator.class}
/// Калькулятор объема параллелепипеда (прямоугольного блока).
/// 
/// Формула: V = длина × ширина × высота
/// {@endtemplate}
class BoxVolumeCalculator implements Calculator {
  static const _length = FieldId('length');
  static const _width = FieldId('width');
  static const _height = FieldId('height');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Объем параллелепипеда',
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
    final length = input[_length]!.inBase;
    final width = input[_width]!.inBase;
    final height = input[_height]!.inBase;

    // Формула: V = длина × ширина × высота
    final volume = length * width * height; // м³

    return [
      CalculationResult(
        label: 'Объем',
        value: UnitValue(
          volume,
          VolumeUnits.cubicMeter,
        ),
      ),
    ];
  }
}
