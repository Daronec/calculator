import 'package:test/test.dart';

import 'package:calc/features/calculator/domain/hydraulics/friction_factor.dart';
import 'package:calc/features/calculator/domain/hydraulics/flow_regime.dart';

/// Unit-тесты для FrictionFactor
/// 
/// Проверяют корректность расчёта коэффициента трения
/// для ламинарного и турбулентного режимов течения.
void main() {
  group('FrictionFactor', () {
    group('Laminar flow', () {
      test('Laminar friction factor is 64/Re', () {
        final f = FrictionFactor.calculate(
          reynolds: 1000,
          diameter_m: 0.1,
          roughness_m: 0.000045,
          regime: FlowRegime.laminar,
        );

        // f = 64 / 1000 = 0.064
        expect(f, closeTo(0.064, 1e-6));
      });

      test('Laminar friction factor for Re = 2000', () {
        final f = FrictionFactor.calculate(
          reynolds: 2000,
          diameter_m: 0.1,
          roughness_m: 0.000045,
          regime: FlowRegime.laminar,
        );

        // f = 64 / 2000 = 0.032
        expect(f, closeTo(0.032, 1e-6));
      });

      test('Laminar friction factor for Re = 500', () {
        final f = FrictionFactor.calculate(
          reynolds: 500,
          diameter_m: 0.1,
          roughness_m: 0.000045,
          regime: FlowRegime.laminar,
        );

        // f = 64 / 500 = 0.128
        expect(f, closeTo(0.128, 1e-6));
      });
    });

    group('Turbulent flow (Swamee–Jain)', () {
      test('Turbulent friction factor for Re = 1e5', () {
        final f = FrictionFactor.calculate(
          reynolds: 1e5,
          diameter_m: 0.1,
          roughness_m: 0.000045, // сталь
          regime: FlowRegime.turbulent,
        );

        // Для Re = 1e5, D = 0.1 м, ε = 0.000045 м
        // Ожидаемое значение f ≈ 0.018-0.022 (зависит от точности формулы)
        expect(f, greaterThan(0.015));
        expect(f, lessThan(0.025));
      });

      test('Turbulent friction factor for Re = 1e6', () {
        final f = FrictionFactor.calculate(
          reynolds: 1e6,
          diameter_m: 0.1,
          roughness_m: 0.000045, // сталь
          regime: FlowRegime.turbulent,
        );

        // Для высоких Re коэффициент трения должен быть меньше
        expect(f, greaterThan(0.010));
        expect(f, lessThan(0.020));
      });

      test('Turbulent friction factor for smooth pipe (PVC)', () {
        final f = FrictionFactor.calculate(
          reynolds: 1e5,
          diameter_m: 0.1,
          roughness_m: 0.0000015, // ПВХ (гладкая труба)
          regime: FlowRegime.turbulent,
        );

        // Для гладкой трубы коэффициент трения должен быть меньше
        expect(f, greaterThan(0.010));
        expect(f, lessThan(0.020));
      });

      test('Turbulent friction factor for rough pipe (cast iron)', () {
        final f = FrictionFactor.calculate(
          reynolds: 1e5,
          diameter_m: 0.1,
          roughness_m: 0.00026, // чугун (шероховатая труба)
          regime: FlowRegime.turbulent,
        );

        // Для шероховатой трубы коэффициент трения должен быть больше
        expect(f, greaterThan(0.020));
        expect(f, lessThan(0.040));
      });
    });

    group('Edge cases', () {
      test('Laminar friction factor for Re = 1', () {
        final f = FrictionFactor.calculate(
          reynolds: 1,
          diameter_m: 0.1,
          roughness_m: 0.000045,
          regime: FlowRegime.laminar,
        );

        // f = 64 / 1 = 64
        expect(f, closeTo(64.0, 1e-6));
      });

      test('Turbulent friction factor for very high Re', () {
        final f = FrictionFactor.calculate(
          reynolds: 1e7,
          diameter_m: 0.1,
          roughness_m: 0.000045,
          regime: FlowRegime.turbulent,
        );

        // Для очень высоких Re коэффициент трения должен быть конечным
        expect(f.isFinite, true);
        expect(f, greaterThan(0.0));
        expect(f, lessThan(1.0));
      });
    });
  });
}
