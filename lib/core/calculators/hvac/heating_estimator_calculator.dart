import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/area.dart';
import '../../units/quantities/temperature.dart';
import '../../units/quantities/power.dart';
import '../../units/quantities/dimensionless.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template heating_estimator_calculator.class}
/// Калькулятор оценки отопления.
/// 
/// Формула: BTU = Площадь × Коэффициент × Разница температур
/// где:
/// - Площадь — в квадратных футах
/// - Коэффициент — зависит от типа помещения (1.0 для жилой комнаты)
/// - Разница температур — в °F
/// - BTU — британские тепловые единицы
/// 
/// Результат конвертируется в ватты (1 BTU/ч ≈ 0.293 Вт)
/// {@endtemplate}
class HeatingEstimatorCalculator implements Calculator {
  static const _area = FieldId('area');
  static const _temperatureDifference = FieldId('temperature_difference');
  static const _roomTypeMultiplier = FieldId('room_type_multiplier');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Оценщик отопления',
        fields: [
          Field(
            id: _area,
            label: 'Площадь помещения',
            quantity: Quantity.area,
            defaultUnit: AreaUnits.squareFoot,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _temperatureDifference,
            label: 'Разница температур',
            quantity: Quantity.temperature,
            defaultUnit: TemperatureUnits.fahrenheit,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _roomTypeMultiplier,
            label: 'Коэффициент типа помещения',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.unit,
            validators: [
              Validators.positive(),
              Validators.min(0.1),
              Validators.max(2.0),
            ],
          ),
        ],
      );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем площадь в базовых единицах (м²)
    final areaM2 = input[_area]!.inBase;

    // Конвертируем м² в фут² (1 м² = 10.764 фут²)
    final areaFt2 = areaM2 * 10.764;

    // Получаем разницу температур
    // Для разницы температур конвертация проще: разница в К = разница в °F × 5/9
    // Поэтому разница в °F = разница в К × 9/5
    // Получаем значение в базовых единицах (Кельвин) и конвертируем в °F
    final tempDiffKelvin = input[_temperatureDifference]!.inBase;
    final tempDiffFahrenheit = tempDiffKelvin * 9 / 5;

    // Получаем коэффициент
    final multiplier = input[_roomTypeMultiplier]!.inBase;

    // Формула: BTU = Площадь (фут²) × Коэффициент × Разница температур (°F)
    final btuPerHour = areaFt2 * multiplier * tempDiffFahrenheit;

    // Конвертируем BTU/ч в ватты (1 BTU/ч = 0.293071 Вт)
    final powerWatts = btuPerHour * 0.293071;

    return [
      CalculationResult(
        label: 'Требуемая мощность отопления',
        value: UnitValue(
          powerWatts,
          PowerUnits.kilowatt,
        ),
      ),
    ];
  }
}
