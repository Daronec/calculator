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

/// {@template elevation_calculator.class}
/// Калькулятор превышений по уклону.
/// 
/// Формула: превышение = (уклон / 100) × расстояние
/// {@endtemplate}
class ElevationCalculator implements Calculator {
  static const _slopePercent = FieldId('slope_percent');
  static const _distance = FieldId('distance');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Расчет превышений',
        fields: [
          Field(
            id: _slopePercent,
            label: 'Уклон, %',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.percent,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _distance,
            label: 'Расстояние',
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
    // Получаем значения в базовых единицах
    final slopePercent = input[_slopePercent]!.inBase;
    final distance = input[_distance]!.inBase;

    // Формула: превышение = (уклон / 100) × расстояние
    final elevation = (slopePercent / 100) * distance;

    return [
      CalculationResult(
        label: 'Превышение',
        value: UnitValue(
          elevation,
          LengthUnits.meter,
        ),
      ),
    ];
  }
}
