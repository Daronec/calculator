import 'package:calc/core/calculators/field_id.dart';
import 'package:calc/core/calculators/hvac/duct_network_calculator.dart';
import 'package:calc/core/hvac/duct_network.dart';
import 'package:calc/core/hvac/duct_section.dart';
import 'package:calc/core/hvac/local_resistance.dart';
import 'package:calc/core/units/quantities/velocity.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DuctNetworkCalculator', () {
    test('calculates critical branch pressure loss', () {
      final network = DuctNetwork([
        [
          DuctSection(
            length: 10,
            hydraulicResistance: 3,
            locals: [LocalResistance(0.5)],
          ),
          DuctSection(
            length: 5,
            hydraulicResistance: 4,
          ),
        ],
        [
          DuctSection(
            length: 20,
            hydraulicResistance: 3,
          ),
        ],
      ]);

      final calc = DuctNetworkCalculator(network);

      final result = calc.calculate({
        FieldId('air_velocity'): UnitValue(5, VelocityUnits.meterPerSecond),
      });

      expect(result.length, 2);
      expect(result.first.label, 'Потери в критической ветке');
      // Критическая ветка должна иметь максимальные потери
      // Ветка 2: 20 * 3 = 60 Па (линейные потери)
      // Ветка 1: (10 * 3) + (5 * 4) + местные = ~57.5 Па
      expect(result.first.value.inBase, greaterThan(50));
    });

    test('finds branch with maximum losses', () {
      final network = DuctNetwork([
        [
          DuctSection(length: 10, hydraulicResistance: 1),
        ],
        [
          DuctSection(length: 20, hydraulicResistance: 2),
        ],
      ]);

      final calc = DuctNetworkCalculator(network);

      final result = calc.calculate({
        FieldId('air_velocity'): UnitValue(5, VelocityUnits.meterPerSecond),
      });

      final critical = result.first.value.inBase;
      final average = result[1].value.inBase;

      expect(critical, greaterThanOrEqualTo(average));
    });
  });
}

