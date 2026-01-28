import 'dart:math' as math;
import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/length.dart';
import '../../units/quantities/dimensionless.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template rafter_length_calculator.class}
/// Калькулятор длины стропил.
/// 
/// Формула: L = √(ширина² + высота²)
/// или
/// Формула: L = ширина / cos(угол)
/// {@endtemplate}
class RafterLengthCalculator implements Calculator {
  static const _width = FieldId('width');
  static const _height = FieldId('height');
  static const _angle = FieldId('angle');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Длина стропил',
        fields: [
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
            required: false,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _angle,
            label: 'Угол, градусы',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.degree,
            required: false,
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
    final width = input[_width]!.inBase;
    final height = input[_height];
    final angle = input[_angle];

    double rafterLength;

    if (height != null && angle == null) {
      // Используем формулу: L = √(ширина² + высота²)
      final heightValue = height.inBase;
      rafterLength = math.sqrt(width * width + heightValue * heightValue);
    } else if (angle != null && height == null) {
      // Используем формулу: L = ширина / cos(угол)
      final angleDegrees = angle.inBase;
      if (angleDegrees <= 0 || angleDegrees >= 90) {
        throw ArgumentError('Угол должен быть в диапазоне (0, 90) градусов');
      }
      final cosAngle = math.cos(angleDegrees * math.pi / 180);
      if (cosAngle == 0) {
        throw ArgumentError('Косинус угла не может быть нулевым');
      }
      rafterLength = width / cosAngle;
    } else {
      throw ArgumentError(
        'Необходимо указать либо высоту, либо угол (но не оба одновременно)',
      );
    }

    return [
      CalculationResult(
        label: 'Длина стропила',
        value: UnitValue(
          rafterLength,
          LengthUnits.meter,
        ),
      ),
    ];
  }
}
