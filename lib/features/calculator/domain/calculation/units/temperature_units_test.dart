import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/temperature.dart';
import 'package:calc/features/calculator/domain/calculation/units/temperature_units.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_operation.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_transform.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UnitTransform', () {
    test('LinearUnit converts correctly', () {
      const transform = LinearUnit(0.001); // мм → м
      expect(transform.toBase(1000.0), 1.0);
      expect(transform.fromBase(1.0), 1000.0);
    });

    test('AffineUnit converts correctly', () {
      // °C → K: base = value + 273.15
      const transform = AffineUnit(a: 1.0, b: 273.15);
      expect(transform.toBase(0.0), 273.15); // 0 °C = 273.15 K
      expect(transform.fromBase(273.15), 0.0); // 273.15 K = 0 °C
      expect(transform.toBase(100.0), 373.15); // 100 °C = 373.15 K
    });

    test('AffineUnit for Fahrenheit', () {
      // °F → K: base = (5/9) × value + (273.15 - 32×5/9)
      // Упрощённо: base = (5/9) × (value - 32) + 273.15
      const transform = AffineUnit(
        a: 5.0 / 9.0,
        b: 273.15 - 32.0 * 5.0 / 9.0,
      );
      final kelvin32F = transform.toBase(32.0); // 32 °F должно быть ≈ 273.15 K
      expect(kelvin32F, closeTo(273.15, 1e-9));
    });
  });

  group('UnitOperation - Temperature', () {
    test('0 °C = 32 °F', () {
      final op = UnitOperation(
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      );
      final result = op.apply(0.0);
      expect(result, closeTo(32.0, 1e-9));
    });

    test('100 °C = 373.15 K', () {
      final op = UnitOperation(
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.kelvin,
      );
      final result = op.apply(100.0);
      expect(result, closeTo(373.15, 1e-9));
    });

    test('32 °F = 0 °C', () {
      final op = UnitOperation(
        from: TemperatureUnits.fahrenheit,
        to: TemperatureUnits.celsius,
      );
      final result = op.apply(32.0);
      expect(result, closeTo(0.0, 1e-9));
    });

    test('212 °F = 100 °C', () {
      final op = UnitOperation(
        from: TemperatureUnits.fahrenheit,
        to: TemperatureUnits.celsius,
      );
      final result = op.apply(212.0);
      expect(result, closeTo(100.0, 1e-9));
    });

    test('temperature chain: °C → °F → K → °C', () {
      var value = 0.0; // 0 °C

      value = UnitOperation(
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      ).apply(value);
      expect(value, closeTo(32.0, 1e-9)); // 32 °F

      value = UnitOperation(
        from: TemperatureUnits.fahrenheit,
        to: TemperatureUnits.kelvin,
      ).apply(value);
      expect(value, closeTo(273.15, 1e-9)); // 273.15 K

      value = UnitOperation(
        from: TemperatureUnits.kelvin,
        to: TemperatureUnits.celsius,
      ).apply(value);
      expect(value, closeTo(0.0, 1e-9)); // 0 °C (roundtrip)
    });

    test('throws on mixing temperature with length', () {
      expect(
        () => UnitOperation(
          from: TemperatureUnits.celsius,
          to: LengthUnits.meter,
        ).apply(0.0),
        throwsArgumentError,
      );
    });
  });

  group('TemperatureUnitsHelper', () {
    test('isTemperature identifies temperature units', () {
      expect(
        TemperatureUnitsHelper.isTemperature(TemperatureUnits.celsius),
        isTrue,
      );
      expect(
        TemperatureUnitsHelper.isTemperature(TemperatureUnits.fahrenheit),
        isTrue,
      );
      expect(
        TemperatureUnitsHelper.isTemperature(TemperatureUnits.kelvin),
        isTrue,
      );
      expect(
        TemperatureUnitsHelper.isTemperature(LengthUnits.meter),
        isFalse,
      );
    });

    test('canMix allows temperature to temperature', () {
      expect(
        TemperatureUnitsHelper.canMix(
          TemperatureUnits.celsius,
          TemperatureUnits.fahrenheit,
        ),
        isTrue,
      );
      expect(
        TemperatureUnitsHelper.canMix(
          TemperatureUnits.fahrenheit,
          TemperatureUnits.kelvin,
        ),
        isTrue,
      );
    });

    test('canMix allows non-temperature to non-temperature', () {
      expect(
        TemperatureUnitsHelper.canMix(
          LengthUnits.meter,
          LengthUnits.foot,
        ),
        isTrue,
      );
    });

    test('canMix forbids mixing temperature with non-temperature', () {
      expect(
        TemperatureUnitsHelper.canMix(
          TemperatureUnits.celsius,
          LengthUnits.meter,
        ),
        isFalse,
      );
      expect(
        TemperatureUnitsHelper.canMix(
          LengthUnits.meter,
          TemperatureUnits.celsius,
        ),
        isFalse,
      );
    });
  });
}

