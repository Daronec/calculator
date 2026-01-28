import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/electrical_current.dart';
import '../../units/quantities/electrical_power.dart';
import '../../units/quantities/electrical_voltage.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template electrical_calculator.class}
/// Калькулятор электрических расчетов.
///
/// Вычисляет один из трех параметров по двум другим:
/// - Ток (I) = Мощность (P) / Напряжение (V)
/// - Напряжение (V) = Мощность (P) / Ток (I)
/// - Мощность (P) = Напряжение (V) × Ток (I)
/// {@endtemplate}
class ElectricalCalculator implements Calculator {
  static const _voltage = FieldId('voltage');
  static const _current = FieldId('current');
  static const _power = FieldId('power');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Электрические расчеты',
        fields: [
          Field(
            id: _voltage,
            label: 'Напряжение',
            quantity: Quantity.electricalVoltage,
            defaultUnit: ElectricalVoltageUnits.volt,
            required: false,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _current,
            label: 'Ток',
            quantity: Quantity.electricalCurrent,
            defaultUnit: ElectricalCurrentUnits.ampere,
            required: false,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _power,
            label: 'Мощность',
            quantity: Quantity.electricalPower,
            defaultUnit: ElectricalPowerUnits.watt,
            required: false,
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
    final voltageValue = input[_voltage]?.inBase;
    final currentValue = input[_current]?.inBase;
    final powerValue = input[_power]?.inBase;

    final results = <CalculationResult>[];

    // Если заданы напряжение и ток, вычисляем мощность
    if (voltageValue != null && currentValue != null && powerValue == null) {
      final calculatedPower = voltageValue * currentValue;
      results.add(
        CalculationResult(
          label: 'Мощность',
          value: UnitValue(
            calculatedPower,
            ElectricalPowerUnits.watt,
          ),
        ),
      );
    }
    // Если заданы напряжение и мощность, вычисляем ток
    else if (voltageValue != null && powerValue != null && currentValue == null) {
      if (voltageValue == 0) {
        throw ArgumentError('Напряжение не может быть равно нулю');
      }
      final calculatedCurrent = powerValue / voltageValue;
      results.add(
        CalculationResult(
          label: 'Ток',
          value: UnitValue(
            calculatedCurrent,
            ElectricalCurrentUnits.ampere,
          ),
        ),
      );
    }
    // Если заданы ток и мощность, вычисляем напряжение
    else if (currentValue != null && powerValue != null && voltageValue == null) {
      if (currentValue == 0) {
        throw ArgumentError('Ток не может быть равен нулю');
      }
      final calculatedVoltage = powerValue / currentValue;
      results.add(
        CalculationResult(
          label: 'Напряжение',
          value: UnitValue(
            calculatedVoltage,
            ElectricalVoltageUnits.volt,
          ),
        ),
      );
    }
    // Если заданы все три параметра, проверяем их соответствие
    else if (voltageValue != null && currentValue != null && powerValue != null) {
      final expectedPower = voltageValue * currentValue;
      final tolerance = 0.01; // 1% допуск
      if ((powerValue - expectedPower).abs() / expectedPower > tolerance) {
        throw ArgumentError(
          'Параметры не соответствуют формуле P = V × I. '
          'Ожидаемая мощность: ${expectedPower.toStringAsFixed(2)} Вт, '
          'заданная: ${powerValue.toStringAsFixed(2)} Вт',
        );
      }
      // Если все параметры заданы и соответствуют, возвращаем их как есть
      results.add(
        CalculationResult(
          label: 'Мощность',
          value: UnitValue(
            powerValue,
            ElectricalPowerUnits.watt,
          ),
        ),
      );
    } else {
      throw ArgumentError(
        'Необходимо задать два из трех параметров: напряжение, ток, мощность',
      );
    }

    return results;
  }
}
