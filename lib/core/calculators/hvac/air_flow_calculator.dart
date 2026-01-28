import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/area.dart';
import '../../units/quantities/volume.dart';
import '../../units/quantities/dimensionless.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template air_flow_calculator.class}
/// Калькулятор расхода воздуха по площади помещения.
/// 
/// Формула: AirFlow = Area × AirExchangeRate
/// где:
/// - Area — площадь помещения (м²)
/// - AirExchangeRate — кратность воздухообмена (м³/ч на м²)
/// {@endtemplate}
class AirFlowCalculator implements Calculator {
  static const _area = FieldId('area');
  static const _airExchange = FieldId('air_exchange');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Расход воздуха',
        fields: [
          Field(
            id: _area,
            label: 'Площадь помещения',
            quantity: Quantity.area,
            defaultUnit: AreaUnits.squareMeter,
            validators: [
              Validators.positive(),
              Validators.min(5.0), // минимум 5 м²
            ],
          ),
          Field(
            id: _airExchange,
            label: 'Кратность воздухообмена',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.unit,
            validators: [
              Validators.positive(),
              Validators.min(1.0), // минимум 1 раз в час
              Validators.max(20.0), // максимум 20 раз в час
            ],
          ),
        ],
      );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем значения в базовых единицах
    final area = input[_area]!.inBase; // м²
    final exchangeRate = input[_airExchange]!.inBase; // безразмерная величина

    // Формула: AirFlow = Area × AirExchangeRate
    // AirExchangeRate интерпретируется как м³/ч на м²
    // Результат в м³/ч
    final airFlowM3h = area * exchangeRate;

    return [
      CalculationResult(
        label: 'Требуемый расход воздуха',
        value: UnitValue(
          airFlowM3h,
          VolumeUnits.cubicMeterPerHour,
        ),
      ),
    ];
  }
}

