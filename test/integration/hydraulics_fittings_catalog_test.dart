import 'package:calc/features/calculator/domain/calculator_engine.dart';
import 'package:calc/features/calculator/data/fittings_catalog_data.dart';
import 'package:test/test.dart';

void main() {
  group('Hydraulics + FittingsCatalog', () {
    test('Fittings increase pressure loss via K-factors', () {
      final engine = CalculatorEngine();

      // Без фитингов
      final noFittingsResult = engine.calculate(
        CalculationInput(
          type: CalculationType.pressureLoss,
          valueSI: 0.0,
          params: {
            'length_m': 10.0,
            'diameter_m': 0.0525,
            'roughness_m': 0.000045,
            'velocity_ms': 1.0,
            'density_kgm3': 1000.0,
            'kinematicViscosity_m2s': 1e-6,
            'k_sum': 0.0, // Нет фитингов
          },
        ),
      );

      // С фитингом (elbow 90° long radius, K = 0.3)
      final withElbowResult = engine.calculate(
        CalculationInput(
          type: CalculationType.pressureLoss,
          valueSI: 0.0,
          params: {
            'length_m': 10.0,
            'diameter_m': 0.0525,
            'roughness_m': 0.000045,
            'velocity_ms': 1.0,
            'density_kgm3': 1000.0,
            'kinematicViscosity_m2s': 1e-6,
            'k_sum': 0.3, // Elbow 90° long radius
          },
        ),
      );

      expect(noFittingsResult.isSuccess, true);
      expect(withElbowResult.isSuccess, true);
      expect(withElbowResult.valueSI!, greaterThan(noFittingsResult.valueSI!),
          reason: 'Local losses must increase dp');
    });

    test('Multiple fittings sum K-factors correctly', () {
      final elbow = fittingsCatalog.find(
        type: 'elbow',
        variant: 'long_radius',
        angleDeg: 90,
      );
      final valve = fittingsCatalog.find(
        type: 'valve',
        variant: 'ball_open',
        angleDeg: null,
      );

      final kSum = elbow.k + valve.k; // 0.3 + 0.05 = 0.35

      expect(kSum, closeTo(0.35, 1e-9));
    });
  });
}
