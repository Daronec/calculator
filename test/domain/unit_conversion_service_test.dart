import 'package:test/test.dart';

import 'package:calc/features/calculator/domain/services/unit_conversion_service_v2.dart';
import 'package:calc/features/calculator/domain/units/unit.dart';

void main() {
  late UnitConversionService units;

  setUp(() {
    units = UnitConversionService();
  });

  group('Length conversions', () {
    test('Length: meter to SI', () {
      expect(units.toSI(1.0, Unit.meter), closeTo(1.0, 1e-12));
    });

    test('Length: meter from SI', () {
      expect(units.fromSI(1.0, Unit.meter), closeTo(1.0, 1e-12));
    });

    test('Length: millimeter to SI', () {
      expect(units.toSI(1000.0, Unit.millimeter), closeTo(1.0, 1e-12));
    });

    test('Length: millimeter from SI', () {
      expect(units.fromSI(1.0, Unit.millimeter), closeTo(1000.0, 1e-9));
    });

    test('Length: centimeter to SI', () {
      expect(units.toSI(100.0, Unit.centimeter), closeTo(1.0, 1e-12));
    });

    test('Length: centimeter from SI', () {
      expect(units.fromSI(1.0, Unit.centimeter), closeTo(100.0, 1e-9));
    });

    test('Length: kilometer to SI', () {
      expect(units.toSI(1.0, Unit.kilometer), closeTo(1000.0, 1e-12));
    });

    test('Length: kilometer from SI', () {
      expect(units.fromSI(1000.0, Unit.kilometer), closeTo(1.0, 1e-12));
    });

    test('Length: inch to SI', () {
      expect(units.toSI(1.0, Unit.inch), closeTo(0.0254, 1e-12));
    });

    test('Length: inch from SI', () {
      expect(units.fromSI(0.0254, Unit.inch), closeTo(1.0, 1e-12));
    });

    test('Length: foot to SI', () {
      expect(units.toSI(1.0, Unit.foot), closeTo(0.3048, 1e-12));
    });

    test('Length: foot from SI', () {
      expect(units.fromSI(0.3048, Unit.foot), closeTo(1.0, 1e-12));
    });

    test('Length: yard to SI', () {
      expect(units.toSI(1.0, Unit.yard), closeTo(0.9144, 1e-12));
    });

    test('Length: yard from SI', () {
      expect(units.fromSI(0.9144, Unit.yard), closeTo(1.0, 1e-12));
    });
  });

  group('Area conversions', () {
    test('Area: square meter to SI', () {
      expect(units.toSI(1.0, Unit.squareMeter), closeTo(1.0, 1e-12));
    });

    test('Area: square inch to SI', () {
      expect(units.toSI(1.0, Unit.squareInch), closeTo(0.00064516, 1e-12));
    });

    test('Area: square inch from SI', () {
      expect(units.fromSI(0.00064516, Unit.squareInch), closeTo(1.0, 1e-12));
    });

    test('Area: square foot to SI', () {
      expect(units.toSI(1.0, Unit.squareFoot), closeTo(0.092903, 1e-12));
    });

    test('Area: square foot from SI', () {
      expect(units.fromSI(0.092903, Unit.squareFoot), closeTo(1.0, 1e-12));
    });
  });

  group('Volume conversions', () {
    test('Volume: cubic meter to SI', () {
      expect(units.toSI(1.0, Unit.cubicMeter), closeTo(1.0, 1e-12));
    });

    test('Volume: cubic inch to SI', () {
      expect(units.toSI(1.0, Unit.cubicInch), closeTo(0.000016387, 1e-12));
    });

    test('Volume: cubic foot to SI', () {
      expect(units.toSI(1.0, Unit.cubicFoot), closeTo(0.0283168, 1e-12));
    });

    test('Volume: liter to SI', () {
      expect(units.toSI(1000.0, Unit.liter), closeTo(1.0, 1e-12));
    });

    test('Volume: liter from SI', () {
      expect(units.fromSI(1.0, Unit.liter), closeTo(1000.0, 1e-9));
    });

    test('Volume: gallon to SI', () {
      expect(units.toSI(1.0, Unit.gallon), closeTo(0.00378541, 1e-12));
    });

    test('Volume: gallon from SI', () {
      expect(units.fromSI(0.00378541, Unit.gallon), closeTo(1.0, 1e-6));
    });
  });

  group('Mass conversions', () {
    test('Mass: kilogram to SI', () {
      expect(units.toSI(1.0, Unit.kilogram), closeTo(1.0, 1e-12));
    });

    test('Mass: gram to SI', () {
      expect(units.toSI(1000.0, Unit.gram), closeTo(1.0, 1e-12));
    });

    test('Mass: pound to SI', () {
      expect(units.toSI(1.0, Unit.pound), closeTo(0.453592, 1e-12));
    });

    test('Mass: pound from SI', () {
      expect(units.fromSI(0.453592, Unit.pound), closeTo(1.0, 1e-12));
    });

    test('Mass: ounce to SI', () {
      expect(units.toSI(1.0, Unit.ounce), closeTo(0.0283495, 1e-12));
    });
  });

  group('Pressure conversions', () {
    test('Pressure: pascal to SI', () {
      expect(units.toSI(500.0, Unit.pascal), closeTo(500.0, 1e-12));
    });

    test('Pressure: bar to SI', () {
      expect(units.toSI(1.0, Unit.bar), closeTo(100000.0, 1e-6));
    });

    test('Pressure: bar from SI', () {
      expect(units.fromSI(100000.0, Unit.bar), closeTo(1.0, 1e-9));
    });

    test('Pressure: psi to SI', () {
      expect(
        units.toSI(1.0, Unit.psi),
        closeTo(6894.757293, 1e-6),
      );
    });

    test('Pressure: psi from SI', () {
      expect(
        units.fromSI(6894.757293, Unit.psi),
        closeTo(1.0, 1e-6),
      );
    });

    test('Pressure: atmosphere to SI', () {
      expect(units.toSI(1.0, Unit.atmosphere), closeTo(101325.0, 1e-6));
    });

    test('Pressure: atmosphere from SI', () {
      expect(units.fromSI(101325.0, Unit.atmosphere), closeTo(1.0, 1e-6));
    });
  });

  group('Speed conversions', () {
    test('Speed: meters per second to SI', () {
      expect(units.toSI(1.0, Unit.metersPerSecond), closeTo(1.0, 1e-12));
    });

    test('Speed: kilometers per hour to SI', () {
      expect(units.toSI(1.0, Unit.kilometersPerHour), closeTo(0.277778, 1e-12));
    });

    test('Speed: miles per hour to SI', () {
      expect(units.toSI(1.0, Unit.milesPerHour), closeTo(0.44704, 1e-12));
    });

    test('Speed: feet per second to SI', () {
      expect(units.toSI(1.0, Unit.feetPerSecond), closeTo(0.3048, 1e-12));
    });

    test('Speed: feet per second from SI', () {
      expect(units.fromSI(0.3048, Unit.feetPerSecond), closeTo(1.0, 1e-12));
    });
  });

  group('Flow conversions', () {
    test('Flow: cubic meter per second to SI', () {
      expect(
        units.toSI(0.5, Unit.cubicMetersPerSecond),
        closeTo(0.5, 1e-12),
      );
    });

    test('Flow: liter per second to SI', () {
      expect(units.toSI(1000.0, Unit.litersPerSecond), closeTo(1.0, 1e-12));
    });

    test('Flow: gallon per minute to SI', () {
      // 1 gpm ≈ 6.309e-5 m³/s
      expect(
        units.toSI(1.0, Unit.gallonsPerMinute),
        closeTo(6.309e-5, 1e-9),
      );
    });

    test('Flow: gallon per minute from SI', () {
      expect(
        units.fromSI(6.309e-5, Unit.gallonsPerMinute),
        closeTo(1.0, 1e-6),
      );
    });

    test('Flow: cubic feet per minute to SI', () {
      expect(
        units.toSI(1.0, Unit.cubicFeetPerMinute),
        closeTo(0.000471947, 1e-12),
      );
    });

    test('Flow: cubic feet per second to SI', () {
      expect(
        units.toSI(1.0, Unit.cubicFeetPerSecond),
        closeTo(0.0283168, 1e-12),
      );
    });
  });

  group('Angle conversions', () {
    test('Angle: radian to SI', () {
      expect(units.toSI(1.0, Unit.radian), closeTo(1.0, 1e-12));
    });

    test('Angle: degree to SI', () {
      expect(units.toSI(90.0, Unit.degree), closeTo(1.5707963267948966, 1e-9)); // π/2
    });

    test('Angle: degree from SI', () {
      expect(units.fromSI(1.5707963267948966, Unit.degree), closeTo(90.0, 1e-6));
    });

    test('Angle: 180 degrees to SI', () {
      expect(units.toSI(180.0, Unit.degree), closeTo(3.141592653589793, 1e-9)); // π
    });

    test('Angle: π radians from SI', () {
      expect(units.fromSI(3.141592653589793, Unit.degree), closeTo(180.0, 1e-6));
    });
  });

  group('Temperature conversions', () {
    test('Temperature: celsius to SI', () {
      expect(units.toSI(0.0, Unit.celsius), closeTo(0.0, 1e-12));
    });

    test('Temperature: fahrenheit to SI', () {
      expect(units.toSI(32.0, Unit.fahrenheit), closeTo(0.0, 1e-6));
    });

    test('Temperature: fahrenheit from SI', () {
      expect(units.fromSI(0.0, Unit.fahrenheit), closeTo(32.0, 1e-6));
    });

    test('Temperature: kelvin to SI', () {
      expect(units.toSI(273.15, Unit.kelvin), closeTo(0.0, 1e-6));
    });

    test('Temperature: kelvin from SI', () {
      expect(units.fromSI(0.0, Unit.kelvin), closeTo(273.15, 1e-6));
    });

    test('Temperature: 100 celsius to fahrenheit', () {
      final si = units.toSI(100.0, Unit.celsius);
      final fahrenheit = units.fromSI(si, Unit.fahrenheit);
      expect(fahrenheit, closeTo(212.0, 1e-6));
    });
  });

  group('Round-trip conversions (CRITICAL)', () {
    test('Length: round-trip conversion (inch)', () {
      final value = 12.345;
      final si = units.toSI(value, Unit.inch);
      final back = units.fromSI(si, Unit.inch);
      expect(back, closeTo(value, 1e-9));
    });

    test('Length: round-trip conversion (foot)', () {
      final value = 5.678;
      final si = units.toSI(value, Unit.foot);
      final back = units.fromSI(si, Unit.foot);
      expect(back, closeTo(value, 1e-9));
    });

    test('Length: round-trip conversion (millimeter)', () {
      final value = 1234.567;
      final si = units.toSI(value, Unit.millimeter);
      final back = units.fromSI(si, Unit.millimeter);
      expect(back, closeTo(value, 1e-9));
    });

    test('Pressure: round-trip conversion (psi)', () {
      final value = 3.2;
      final si = units.toSI(value, Unit.psi);
      final back = units.fromSI(si, Unit.psi);
      expect(back, closeTo(value, 1e-6));
    });

    test('Pressure: round-trip conversion (bar)', () {
      final value = 2.5;
      final si = units.toSI(value, Unit.bar);
      final back = units.fromSI(si, Unit.bar);
      expect(back, closeTo(value, 1e-6));
    });

    test('Volume: round-trip conversion (gallon)', () {
      final value = 10.5;
      final si = units.toSI(value, Unit.gallon);
      final back = units.fromSI(si, Unit.gallon);
      expect(back, closeTo(value, 1e-6));
    });

    test('Volume: round-trip conversion (liter)', () {
      final value = 100.0;
      final si = units.toSI(value, Unit.liter);
      final back = units.fromSI(si, Unit.liter);
      expect(back, closeTo(value, 1e-9));
    });

    test('Flow: round-trip conversion (gpm)', () {
      final value = 50.0;
      final si = units.toSI(value, Unit.gallonsPerMinute);
      final back = units.fromSI(si, Unit.gallonsPerMinute);
      expect(back, closeTo(value, 1e-6));
    });

    test('Angle: round-trip conversion (degree)', () {
      final value = 45.0;
      final si = units.toSI(value, Unit.degree);
      final back = units.fromSI(si, Unit.degree);
      expect(back, closeTo(value, 1e-6));
    });

    test('Speed: round-trip conversion (feet per second)', () {
      final value = 10.0;
      final si = units.toSI(value, Unit.feetPerSecond);
      final back = units.fromSI(si, Unit.feetPerSecond);
      expect(back, closeTo(value, 1e-9));
    });

    test('Mass: round-trip conversion (pound)', () {
      final value = 5.0;
      final si = units.toSI(value, Unit.pound);
      final back = units.fromSI(si, Unit.pound);
      expect(back, closeTo(value, 1e-9));
    });
  });

  group('SI boundary protection', () {
    test('SI values remain unchanged for base units', () {
      // Meter
      expect(units.toSI(1.0, Unit.meter), 1.0);
      expect(units.fromSI(1.0, Unit.meter), 1.0);

      // Pascal
      expect(units.toSI(1.0, Unit.pascal), 1.0);
      expect(units.fromSI(1.0, Unit.pascal), 1.0);

      // Cubic meter
      expect(units.toSI(1.0, Unit.cubicMeter), 1.0);
      expect(units.fromSI(1.0, Unit.cubicMeter), 1.0);

      // Radian
      expect(units.toSI(1.0, Unit.radian), 1.0);
      expect(units.fromSI(1.0, Unit.radian), 1.0);
    });

    test('Zero values handled correctly', () {
      expect(units.toSI(0.0, Unit.inch), 0.0);
      expect(units.fromSI(0.0, Unit.inch), 0.0);
      expect(units.toSI(0.0, Unit.psi), 0.0);
      expect(units.fromSI(0.0, Unit.psi), 0.0);
    });

    test('Negative values handled correctly', () {
      expect(units.toSI(-10.0, Unit.inch), closeTo(-0.254, 1e-12));
      expect(units.fromSI(-0.254, Unit.inch), closeTo(-10.0, 1e-12));
    });
  });

  group('Known conversion values', () {
    test('1 foot = 12 inches in SI', () {
      final footInSI = units.toSI(1.0, Unit.foot);
      final inchInSI = units.toSI(12.0, Unit.inch);
      expect(footInSI, closeTo(inchInSI, 1e-12));
    });

    test('1 yard = 3 feet in SI', () {
      final yardInSI = units.toSI(1.0, Unit.yard);
      final feetInSI = units.toSI(3.0, Unit.foot);
      expect(yardInSI, closeTo(feetInSI, 1e-12));
    });

    test('1 bar = 100000 Pa', () {
      final barInSI = units.toSI(1.0, Unit.bar);
      final paInSI = units.toSI(100000.0, Unit.pascal);
      expect(barInSI, closeTo(paInSI, 1e-6));
    });

    test('1000 liters = 1 cubic meter', () {
      final litersInSI = units.toSI(1000.0, Unit.liter);
      final cubicMeterInSI = units.toSI(1.0, Unit.cubicMeter);
      expect(litersInSI, closeTo(cubicMeterInSI, 1e-12));
    });
  });
}
