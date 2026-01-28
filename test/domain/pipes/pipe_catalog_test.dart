import 'package:calc/features/calculator/data/pipe_catalog_data.dart';
import 'package:calc/features/calculator/domain/errors/calculation_error.dart';
import 'package:calc/features/calculator/domain/hydraulics/roughness.dart';
import 'package:test/test.dart';

void main() {
  group('PipeCatalog', () {
    test('find returns correct pipe spec for steel', () {
      final pipe = pipeCatalog.find(
        material: 'steel',
        nominalInch: 2.0,
      );

      expect(pipe.material, 'steel');
      expect(pipe.nominalInch, 2.0);
      expect(pipe.innerDiameter_m, closeTo(0.0525, 1e-6));
      expect(pipe.outerDiameter_m, closeTo(0.0603, 1e-6));
      expect(pipe.roughness_m, closeTo(Roughness.steel, 1e-9));
    });

    test('find returns correct pipe spec for PVC', () {
      final pipe = pipeCatalog.find(
        material: 'pvc',
        nominalInch: 2.0,
      );

      expect(pipe.material, 'pvc');
      expect(pipe.nominalInch, 2.0);
      expect(pipe.innerDiameter_m, closeTo(0.0525, 1e-6)); // 2.067" * 0.0254
      expect(pipe.outerDiameter_m, closeTo(0.0603, 1e-6)); // 2.375" * 0.0254
      expect(pipe.roughness_m, closeTo(Roughness.pvc, 1e-9));
    });

    test('find throws CalculationError for non-existent pipe', () {
      expect(
        () => pipeCatalog.find(
          material: 'steel',
          nominalInch: 50.0, // Такого размера нет в каталоге
        ),
        throwsA(isA<CalculationError>()),
      );
    });

    test('sizesForMaterial returns correct sizes', () {
      final sizes = pipeCatalog.sizesForMaterial('steel');
      expect(sizes, contains(0.5));
      expect(sizes, contains(1.0));
      expect(sizes, contains(2.0));
      expect(sizes, isA<List<double>>());
    });

    test('getAvailableMaterials returns all materials', () {
      final materials = pipeCatalog.getAvailableMaterials();
      expect(materials, contains('steel'));
      expect(materials, contains('pvc'));
      expect(materials, contains('copper'));
    });
  });
}
