import 'dart:math' as math;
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

/// {@template cylinder_volume_calculator.class}
/// Калькулятор объема цилиндра.
/// 
/// Формула: V = π × r² × h
/// где r — радиус, h — высота
/// {@endtemplate}
class CylinderVolumeCalculator implements Calculator {
  static const _radius = FieldId('radius');
  static const _height = FieldId('height');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Объем цилиндра',
        fields: [
          Field(
            id: _radius,
            label: 'Радиус',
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
    final radius = input[_radius]!.inBase;
    final height = input[_height]!.inBase;

    // Формула: V = π × r² × h
    final volume = math.pi * radius * radius * height; // м³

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
