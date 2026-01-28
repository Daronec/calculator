import 'dart:math' as math;
import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/length.dart';
import '../../units/quantities/area.dart';
import '../../units/quantities/dimensionless.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template roof_area_double_calculator.class}
/// Калькулятор площади двускатной кровли.
/// 
/// Формула: A = 2 × (длина × ширина / cos(угол))
/// {@endtemplate}
class RoofAreaDoubleCalculator implements Calculator {
  static const _length = FieldId('length');
  static const _width = FieldId('width');
  static const _angle = FieldId('angle');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Площадь кровли (двускатная)',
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
            id: _angle,
            label: 'Угол наклона, градусы',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.degree,
            validators: [
              Validators.positive(),
              Validators.min(0.1),
              Validators.max(89.9),
            ],
          ),
        ],
      );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем значения в базовых единицах
    final length = input[_length]!.inBase;
    final width = input[_width]!.inBase;
    final angleDegrees = input[_angle]!.inBase;

    if (angleDegrees <= 0 || angleDegrees >= 90) {
      throw ArgumentError('Угол должен быть в диапазоне (0, 90) градусов');
    }

    // Формула: A = 2 × (длина × ширина / cos(угол))
    final cosAngle = math.cos(angleDegrees * math.pi / 180);
    if (cosAngle == 0) {
      throw ArgumentError('Косинус угла не может быть нулевым');
    }
    final area = 2 * (length * width / cosAngle); // м²

    return [
      CalculationResult(
        label: 'Площадь кровли',
        value: UnitValue(
          area,
          AreaUnits.squareMeter,
        ),
      ),
    ];
  }
}
