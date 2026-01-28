import 'package:calc/core/hvac/equipment/fan_curve.dart';
import 'package:calc/core/hvac/system_curve.dart';
import 'package:calc/core/hvac/system_curve_calculator.dart';
import 'package:calc/core/hvac/working_point_solver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WorkingPointSolver', () {
    test('finds intersection of fan and system curves', () {
      final fanCurve = FanCurve([
        CurvePoint(0.5, 1200),
        CurvePoint(1.0, 800),
        CurvePoint(1.5, 500),
      ]);

      final system = SystemCurveCalculator.fromPoint(
        flow: 0.8,
        pressure: 700,
      );

      final wp = WorkingPointSolver.solve(
        fanCurve: fanCurve,
        systemCurve: system,
      );

      expect(wp, isNotNull);
      expect(wp!.flow, greaterThan(0.5));
      expect(wp.flow, lessThan(1.5));
      expect(wp.pressure, greaterThan(0));
    });

    test('returns null when curves do not intersect', () {
      final fanCurve = FanCurve([
        CurvePoint(0.5, 100),
        CurvePoint(1.0, 50),
      ]);

      final system = SystemCurveCalculator.fromPoint(
        flow: 0.8,
        pressure: 1000, // Очень высокое давление
      );

      final wp = WorkingPointSolver.solve(
        fanCurve: fanCurve,
        systemCurve: system,
      );

      expect(wp, isNull);
    });

    test('handles empty fan curve', () {
      final fanCurve = FanCurve([]);
      final system = SystemCurve(k: 1000);

      final wp = WorkingPointSolver.solve(
        fanCurve: fanCurve,
        systemCurve: system,
      );

      expect(wp, isNull);
    });
  });
}

