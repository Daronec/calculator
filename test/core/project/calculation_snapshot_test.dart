import 'package:calc/core/calculators/field_id.dart';
import 'package:calc/core/calculators/hvac/air_flow_calculator.dart';
import 'package:calc/core/project/calculation_snapshot.dart';
import 'package:calc/core/project/calculation_snapshot_builder.dart';
import 'package:calc/core/units/quantities/area.dart';
import 'package:calc/core/units/quantities/dimensionless.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculationSnapshotBuilder', () {
    test('builds snapshot with base values', () {
      final calc = AirFlowCalculator();
      final input = {
        FieldId('area'): UnitValue(20, AreaUnits.squareMeter),
        FieldId('air_exchange'): UnitValue(3, DimensionlessUnits.unit),
      };

      final results = calc.calculate(input);

      final snapshot = CalculationSnapshotBuilder.build(
        calculator: calc,
        input: input,
        results: results,
      );

      expect(snapshot.inputBaseValues['area'], 20);
      expect(snapshot.inputUnits['area'], 'm2');
      expect(snapshot.resultsBaseValues.isNotEmpty, true);
    });

    test('stores all input fields in base units', () {
      final calc = AirFlowCalculator();
      final input = {
        FieldId('area'): UnitValue(200000, AreaUnits.squareCentimeter),
        FieldId('air_exchange'): UnitValue(3, DimensionlessUnits.unit),
      };

      final results = calc.calculate(input);
      final snapshot = CalculationSnapshotBuilder.build(
        calculator: calc,
        input: input,
        results: results,
      );

      // 200000 см² = 20 м² в базовых единицах
      expect(snapshot.inputBaseValues['area'], 20);
    });
  });

  group('CalculationSnapshot', () {
    test('stores base values correctly', () {
      final snapshot = CalculationSnapshot(
        inputBaseValues: {'area': 20.0, 'air_exchange': 3.0},
        inputUnits: {'area': 'm2', 'air_exchange': 'unit'},
        resultsBaseValues: {'air_flow': 60.0},
      );

      expect(snapshot.inputBaseValues['area'], 20.0);
      expect(snapshot.inputUnits['area'], 'm2');
      expect(snapshot.resultsBaseValues['air_flow'], 60.0);
    });
  });
}

