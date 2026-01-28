import 'package:test/test.dart';

import 'package:calc/features/calculator/domain/services/unit_conversion_service_v2.dart';
import 'package:calc/features/calculator/domain/units/unit.dart';

/// Guard Test 3: UnitConversion — round-trip инвариант
/// 
/// Это фундаментальный инвариант всей архитектуры:
/// unit → SI → unit = то же самое значение
/// 
/// Если он сломается — сломается всё.
/// 
/// ❗ КРИТИЧНО: Конвертация должна быть обратимой с высокой точностью.
void main() {
  late UnitConversionService units;

  setUp(() {
    units = UnitConversionService();
  });

  group('Guard: UnitConversion round-trip preserves value', () {
    test('Length: inch round-trip', () {
      const original = 12.34;
      final si = units.toSI(original, Unit.inch);
      final back = units.fromSI(si, Unit.inch);

      expect(back, closeTo(original, 1e-9));
    });

    test('Length: foot round-trip', () {
      const original = 5.67;
      final si = units.toSI(original, Unit.foot);
      final back = units.fromSI(si, Unit.foot);

      expect(back, closeTo(original, 1e-9));
    });

    test('Length: meter round-trip', () {
      const original = 100.0;
      final si = units.toSI(original, Unit.meter);
      final back = units.fromSI(si, Unit.meter);

      expect(back, closeTo(original, 1e-9));
    });

    test('Volume: gallon round-trip', () {
      const original = 10.5;
      final si = units.toSI(original, Unit.gallon);
      final back = units.fromSI(si, Unit.gallon);

      expect(back, closeTo(original, 1e-9));
    });

    test('Volume: liter round-trip', () {
      const original = 25.0;
      final si = units.toSI(original, Unit.liter);
      final back = units.fromSI(si, Unit.liter);

      expect(back, closeTo(original, 1e-9));
    });

    test('Pressure: psi round-trip', () {
      const original = 14.7;
      final si = units.toSI(original, Unit.psi);
      final back = units.fromSI(si, Unit.psi);

      expect(back, closeTo(original, 1e-6)); // psi имеет меньшую точность
    });

    test('Pressure: pascal round-trip', () {
      const original = 101325.0;
      final si = units.toSI(original, Unit.pascal);
      final back = units.fromSI(si, Unit.pascal);

      expect(back, closeTo(original, 1e-9));
    });

    test('Mass: pound round-trip', () {
      const original = 100.0;
      final si = units.toSI(original, Unit.pound);
      final back = units.fromSI(si, Unit.pound);

      expect(back, closeTo(original, 1e-9));
    });

    test('Mass: kilogram round-trip', () {
      const original = 50.0;
      final si = units.toSI(original, Unit.kilogram);
      final back = units.fromSI(si, Unit.kilogram);

      expect(back, closeTo(original, 1e-9));
    });

    test('Temperature: celsius round-trip', () {
      const original = 25.0;
      final si = units.toSI(original, Unit.celsius);
      final back = units.fromSI(si, Unit.celsius);

      expect(back, closeTo(original, 1e-9));
    });

    test('Temperature: fahrenheit round-trip', () {
      const original = 68.0;
      final si = units.toSI(original, Unit.fahrenheit);
      final back = units.fromSI(si, Unit.fahrenheit);

      expect(back, closeTo(original, 1e-6)); // fahrenheit имеет меньшую точность из-за конверсии
    });

    test('Speed: metersPerSecond round-trip', () {
      const original = 10.0;
      final si = units.toSI(original, Unit.metersPerSecond);
      final back = units.fromSI(si, Unit.metersPerSecond);

      expect(back, closeTo(original, 1e-9));
    });

    test('All length units round-trip', () {
      const testValue = 1.0;
      final lengthUnits = [
        Unit.meter,
        Unit.millimeter,
        Unit.centimeter,
        Unit.kilometer,
        Unit.inch,
        Unit.foot,
        Unit.yard,
      ];

      for (final unit in lengthUnits) {
        final si = units.toSI(testValue, unit);
        final back = units.fromSI(si, unit);

        expect(
          back,
          closeTo(testValue, 1e-9),
          reason: 'Round-trip failed for $unit',
        );
      }
    });
  });
}
