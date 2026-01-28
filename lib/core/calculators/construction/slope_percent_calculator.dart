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

/// {@template slope_percent_calculator.class}
/// Калькулятор уклона в процентах.
/// 
/// Формула: уклон = (подъем / горизонтальное_расстояние) × 100
/// {@endtemplate}
class SlopePercentCalculator implements Calculator {
  static const _rise = FieldId('rise');
  static const _run = FieldId('run');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Уклон в процентах',
        fields: [
          Field(
            id: _rise,
            label: 'Подъем',
            quantity: Quantity.length,
            defaultUnit: LengthUnits.meter,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _run,
            label: 'Горизонтальное расстояние',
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
    final rise = input[_rise]!.inBase;
    final run = input[_run]!.inBase;

    if (run == 0) {
      throw ArgumentError('Горизонтальное расстояние не может быть равно нулю');
    }

    // Формула: уклон = (подъем / горизонтальное_расстояние) × 100
    final slopePercent = (rise / run) * 100;

    return [
      CalculationResult(
        label: 'Уклон',
        value: UnitValue(
          slopePercent,
          DimensionlessUnits.percent,
        ),
      ),
    ];
  }
}
