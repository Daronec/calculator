import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/area.dart';
import '../../units/quantities/dimensionless.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template brick_count_calculator.class}
/// Калькулятор количества кирпичей/блоков.
/// 
/// Формула: количество = (площадь_стены - площадь_проемов) / площадь_одного_блока × (1 + запас)
/// {@endtemplate}
class BrickCountCalculator implements Calculator {
  static const _wallArea = FieldId('wall_area');
  static const _openingArea = FieldId('opening_area');
  static const _brickArea = FieldId('brick_area');
  static const _wasteFactor = FieldId('waste_factor');

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Количество кирпича/блоков',
        fields: [
          Field(
            id: _wallArea,
            label: 'Площадь стены',
            quantity: Quantity.area,
            defaultUnit: AreaUnits.squareMeter,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _openingArea,
            label: 'Площадь проемов',
            quantity: Quantity.area,
            defaultUnit: AreaUnits.squareMeter,
            validators: [
              Validators.nonNegative(),
            ],
          ),
          Field(
            id: _brickArea,
            label: 'Площадь одного блока',
            quantity: Quantity.area,
            defaultUnit: AreaUnits.squareMeter,
            validators: [
              Validators.positive(),
            ],
          ),
          Field(
            id: _wasteFactor,
            label: 'Коэффициент запаса',
            quantity: Quantity.dimensionless,
            defaultUnit: DimensionlessUnits.unit,
            validators: [
              Validators.min(1.0),
              Validators.max(2.0),
            ],
          ),
        ],
      );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем значения в базовых единицах (м²)
    final wallArea = input[_wallArea]!.inBase;
    final openingArea = input[_openingArea]?.inBase ?? 0.0;
    final brickArea = input[_brickArea]!.inBase;
    final wasteFactor = input[_wasteFactor]!.inBase;

    if (openingArea > wallArea) {
      throw ArgumentError('Площадь проемов не может быть больше площади стены');
    }

    // Формула: количество = (площадь_стены - площадь_проемов) / площадь_одного_блока × запас
    final netArea = wallArea - openingArea;
    final count = (netArea / brickArea) * wasteFactor;

    return [
      CalculationResult(
        label: 'Количество блоков',
        value: UnitValue(
          count,
          DimensionlessUnits.unit,
        ),
      ),
    ];
  }
}
