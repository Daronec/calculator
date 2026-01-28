import 'package:calc/features/calculator/domain/calculator_engine.dart';
import 'package:calc/features/calculator/data/pipe_catalog_data.dart';
import 'package:test/test.dart';

void main() {
  group('Hydraulics + PipeCatalog', () {
    test('Pipe roughness from catalog affects pressure loss', () {
      final engine = CalculatorEngine();

      // Steel (roughness high = 0.000045 m)
      final steelResult = engine.calculate(
        CalculationInput(
          type: CalculationType.pressureLoss,
          valueSI: 0.0,
          params: {
            'length_m': 10.0,
            'diameter_m': 0.0525, // 2" steel
            'roughness_m': 0.000045, // Steel roughness
            'velocity_ms': 1.0,
            'density_kgm3': 1000.0,
            'kinematicViscosity_m2s': 1e-6,
            'k_sum': 0.0,
          },
        ),
      );

      // PVC (roughness low = 0.0000015 m)
      final pvcResult = engine.calculate(
        CalculationInput(
          type: CalculationType.pressureLoss,
          valueSI: 0.0,
          params: {
            'length_m': 10.0,
            'diameter_m': 0.054, // 2" PVC
            'roughness_m': 0.0000015, // PVC roughness
            'velocity_ms': 1.0,
            'density_kgm3': 1000.0,
            'kinematicViscosity_m2s': 1e-6,
            'k_sum': 0.0,
          },
        ),
      );

      expect(steelResult.isSuccess, true);
      expect(pvcResult.isSuccess, true);
      expect(steelResult.valueSI!, greaterThan(pvcResult.valueSI!),
          reason: 'Steel must have higher losses than PVC due to higher roughness');
    });

    test('Pipe catalog provides correct roughness values', () {
      final steelPipe = pipeCatalog.find(material: 'steel', nominalInch: 2.0);
      final pvcPipe = pipeCatalog.find(material: 'pvc', nominalInch: 2.0);

      expect(steelPipe.roughness_m, closeTo(0.000045, 1e-9));
      expect(pvcPipe.roughness_m, closeTo(0.0000015, 1e-9));
      expect(steelPipe.roughness_m, greaterThan(pvcPipe.roughness_m));
    });
  });
}
