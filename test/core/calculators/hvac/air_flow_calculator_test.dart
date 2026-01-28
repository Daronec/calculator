import 'package:calc/core/calculators/field_id.dart';
import 'package:calc/core/calculators/hvac/air_flow_calculator.dart';
import 'package:calc/core/units/quantities/area.dart';
import 'package:calc/core/units/quantities/dimensionless.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AirFlowCalculator', () {
    test('calculates air flow by area and exchange rate', () {
      final calc = AirFlowCalculator();

      final result = calc.calculate({
        FieldId('area'): UnitValue(20, AreaUnits.squareMeter),
        FieldId('air_exchange'): UnitValue(3, DimensionlessUnits.unit),
      });

      expect(result.length, 1);
      expect(result.first.label, 'Требуемый расход воздуха');
      // 20 * 3 = 60 м³/ч, но базовая единица для volume - м³/с
      // 60 м³/ч = 60/3600 м³/с = 0.0167 м³/с
      expect(result.first.value.inBase, closeTo(60.0 / 3600, 0.0001));
    });

    test('handles different area units', () {
      final calc = AirFlowCalculator();

      final result = calc.calculate({
        FieldId('area'): UnitValue(200000, AreaUnits.squareCentimeter),
        FieldId('air_exchange'): UnitValue(3, DimensionlessUnits.unit),
      });

      // 200000 см² = 20 м², результат 60 м³/ч = 60/3600 м³/с
      expect(result.first.value.inBase, closeTo(60.0 / 3600, 0.0001));
    });

    test('validates minimum area', () {
      final calc = AirFlowCalculator();
      final schema = calc.schema;

      final areaField = schema.fields.firstWhere(
        (f) => f.id.value == 'area',
      );

      expect(areaField.validators.length, greaterThan(0));
    });
  });
}

