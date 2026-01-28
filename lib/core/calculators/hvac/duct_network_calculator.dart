import '../../hvac/air_properties.dart';
import '../../hvac/duct_network.dart';
import '../../units/quantities/pressure.dart';
import '../../units/quantities/velocity.dart';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../validators.dart';
import 'duct_section_calculator.dart';

/// {@template duct_network_calculator.class}
/// Калькулятор потерь давления в сети воздуховодов.
/// 
/// Считает потери по каждой ветке и находит критическую ветку
/// (ветку с максимальными потерями).
/// {@endtemplate}
class DuctNetworkCalculator implements Calculator {
  /// Сеть воздуховодов
  final DuctNetwork network;

  static const _airVelocity = FieldId('air_velocity');

  /// {@macro duct_network_calculator.class}
  const DuctNetworkCalculator(this.network);

  @override
  CalculatorSchema get schema => CalculatorSchema(
        title: 'Потери давления в сети воздуховодов',
        fields: [
          Field(
            id: _airVelocity,
            label: 'Скорость воздуха',
            quantity: Quantity.velocity,
            defaultUnit: VelocityUnits.meterPerSecond,
            validators: [
              Validators.positive(),
              Validators.max(15.0), // максимум 15 м/с
            ],
          ),
        ],
      );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем скорость в базовых единицах (м/с)
    final airVelocity = input[_airVelocity]!.inBase;
    final air = AirProperties();

    // Считаем потери по каждой ветке
    final losses = network.branches.map((branch) {
      return branch.fold<double>(
        0.0,
        (sum, section) {
          return sum +
              DuctSectionCalculator.pressureLoss(
                section,
                airVelocity,
                air,
              );
        },
      );
    }).toList();

    // Находим критическую ветку (с максимальными потерями)
    final criticalLoss = losses.reduce((a, b) => a > b ? a : b);

    // Считаем средние потери
    final averageLoss = losses.reduce((a, b) => a + b) / losses.length;

    return [
      CalculationResult(
        label: 'Потери в критической ветке',
        value: UnitValue(
          criticalLoss,
          PressureUnits.pascal,
        ),
      ),
      CalculationResult(
        label: 'Средние потери',
        value: UnitValue(
          averageLoss,
          PressureUnits.pascal,
        ),
      ),
    ];
  }
}

