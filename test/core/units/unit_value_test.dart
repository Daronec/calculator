import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/pressure.dart';
import 'package:calc/core/units/quantities/temperature.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UnitValue', () {
    test('length conversion mm → m', () {
      final v = UnitValue(2500, LengthUnits.millimeter);
      final result = v.to(LengthUnits.meter);

      expect(result.value, 2.5);
      expect(result.unit.id, 'm');
    });

    test('unit change keeps physical value', () {
      final v = UnitValue(1, LengthUnits.meter);
      final mm = v.to(LengthUnits.millimeter);

      expect(mm.value, 1000);
      expect(mm.inBase, 1.0);
    });

    test('pressure conversion Pa → kPa', () {
      final v = UnitValue(5000, PressureUnits.pascal);
      final result = v.to(PressureUnits.kilopascal);

      expect(result.value, 5.0);
    });

    test('temperature conversion Celsius → Kelvin', () {
      final v = UnitValue(20, TemperatureUnits.celsius);
      final kelvin = v.to(TemperatureUnits.kelvin);

      expect(kelvin.value, closeTo(293.15, 0.01));
    });

    test('temperature conversion Fahrenheit → Celsius', () {
      final v = UnitValue(68, TemperatureUnits.fahrenheit);
      final celsius = v.to(TemperatureUnits.celsius);

      expect(celsius.value, closeTo(20, 0.1));
    });

    test('throws error when converting different quantities', () {
      final length = UnitValue(1, LengthUnits.meter);
      final pressure = PressureUnits.pascal;

      expect(
        () => length.to(pressure),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('inBase returns value in base unit', () {
      final v = UnitValue(2.5, LengthUnits.meter);
      expect(v.inBase, 2.5);

      final mm = UnitValue(2500, LengthUnits.millimeter);
      expect(mm.inBase, 2.5);
    });
  });
}

