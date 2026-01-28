import 'package:calc/core/hvac/system_curve.dart';
import 'package:calc/core/hvac/system_curve_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SystemCurve', () {
    test('calculates pressure at given flow', () {
      final curve = SystemCurve(k: 1000);

      expect(curve.pressureAt(0.5), 250); // 1000 * 0.5² = 250
      expect(curve.pressureAt(1.0), 1000); // 1000 * 1.0² = 1000
    });

    test('follows quadratic law', () {
      final curve = SystemCurve(k: 1000);

      final p1 = curve.pressureAt(1.0);
      final p2 = curve.pressureAt(2.0);

      // При удвоении расхода давление увеличивается в 4 раза
      expect(p2, closeTo(p1 * 4, 0.1));
    });
  });

  group('SystemCurveCalculator', () {
    test('creates curve from point', () {
      final system = SystemCurveCalculator.fromPoint(
        flow: 0.8,
        pressure: 700,
      );

      // Проверяем, что кривая проходит через заданную точку
      expect(system.pressureAt(0.8), closeTo(700, 1));
    });

    test('calculates correct K coefficient', () {
      final system = SystemCurveCalculator.fromPoint(
        flow: 1.0,
        pressure: 1000,
      );

      // K = P / Q² = 1000 / 1.0² = 1000
      expect(system.k, 1000);
    });

    test('throws error for zero flow', () {
      expect(
        () => SystemCurveCalculator.fromPoint(
          flow: 0,
          pressure: 100,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}

