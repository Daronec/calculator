import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/volume.dart';
import '../../units/quantities/pressure.dart';
import '../../units/quantities/power.dart';
import '../../units/quantities/dimensionless.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template fan_selection_calculator.class}
/// Калькулятор подбора вентилятора по расходу воздуха и потерям давления.
/// 
/// Формула: P = (Q × ΔP) / (η × 1000)
/// где:
/// - Q — расход воздуха (м³/с)
/// - ΔP — потери давления (Па)
/// - η — КПД вентилятора (0-1)
/// - P — мощность (кВт)
/// 
/// Также учитывается запас по давлению.
/// {@endtemplate}
class FanSelectionCalculator implements Calculator {
  static const _airFlow = FieldId('air_flow');
  static const _pressureLoss = FieldId('pressure_loss');
  static const _efficiency = FieldId('efficiency');
  static const _reserve = FieldId('reserve');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Подбор вентилятора',
        fields: [
          Field(
            id: _airFlow,
            label: 'Расход воздуха',
            quantity: Quantity.volume,
            defaultUnit: VolumeUnits.cubicMeterPerSecond,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _pressureLoss,
            label: 'Суммарные потери давления',
            quantity: Quantity.pressure,
            defaultUnit: PressureUnits.pascal,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _efficiency,
            label: 'КПД вентилятора',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.percent,
            validators: [
              Validators.min(0.1), // минимум 10%
              Validators.max(0.9), // максимум 90%
            ],
          ),
          Field(
            id: _reserve,
            label: 'Запас по давлению',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.percent,
            validators: [
              Validators.min(0.0),
              Validators.max(0.5), // максимум 50%
            ],
          ),
        ],
      );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем значения в базовых единицах
    final q = input[_airFlow]!.inBase; // м³/с
    final dp = input[_pressureLoss]!.inBase; // Па
    final eta = input[_efficiency]!.inBase; // 0..1 (процент конвертируется в долю)
    final reserve = input[_reserve]!.inBase; // 0..1 (процент конвертируется в долю)

    // Учитываем запас по давлению
    final effectiveDp = dp * (1 + reserve);

    // Формула: P = (Q × ΔP) / (η × 1000)
    // где P в кВт, Q в м³/с, ΔP в Па, η в долях (0-1)
    final powerKw = (q * effectiveDp) / (eta * 1000);

    return [
      CalculationResult(
        label: 'Требуемое давление',
        value: UnitValue(
          effectiveDp,
          PressureUnits.pascal,
        ),
      ),
      CalculationResult(
        label: 'Требуемая мощность',
        value: UnitValue(
          powerKw,
          PowerUnits.kilowatt,
        ),
      ),
    ];
  }
}

