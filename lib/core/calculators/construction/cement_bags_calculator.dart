import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/volume.dart';
import '../../units/quantities/weight.dart';
import '../../units/quantities/dimensionless.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template cement_bags_calculator.class}
/// Калькулятор количества мешков цемента.
/// 
/// Формула: мешки = (объем_бетона × кг_цемента_на_м³) / вес_мешка
/// {@endtemplate}
class CementBagsCalculator implements Calculator {
  static const _concreteVolume = FieldId('concrete_volume');
  static const _cementPerCubicMeter = FieldId('cement_per_cubic_meter');
  static const _bagWeight = FieldId('bag_weight');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Количество мешков цемента',
        fields: [
          Field(
            id: _concreteVolume,
            label: 'Объем бетона',
            quantity: Quantity.volume,
            defaultUnit: VolumeUnits.cubicMeter,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _cementPerCubicMeter,
            label: 'Расход цемента на м³',
            quantity: Quantity.weight,
            defaultUnit: WeightUnits.kilogram,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _bagWeight,
            label: 'Вес мешка',
            quantity: Quantity.weight,
            defaultUnit: WeightUnits.kilogram,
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
    final concreteVolume = input[_concreteVolume]!.inBase; // м³
    final cementPerCubicMeter = input[_cementPerCubicMeter]!.inBase; // кг
    final bagWeight = input[_bagWeight]!.inBase; // кг

    // Формула: мешки = (объем_бетона × кг_цемента_на_м³) / вес_мешка
    final totalCement = concreteVolume * cementPerCubicMeter;
    final bags = totalCement / bagWeight;

    return [
      CalculationResult(
        label: 'Количество мешков',
        value: UnitValue(
          bags,
          DimensionlessUnits.unit,
        ),
      ),
    ];
  }
}
