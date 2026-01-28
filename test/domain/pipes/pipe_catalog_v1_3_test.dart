import 'package:calc/features/calculator/domain/pipes/pipe_catalog_legacy.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_catalog_v1_3.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_spec_v1_3.dart';
import 'package:calc/features/calculator/domain/hydraulics/roughness.dart';
import 'package:calc/features/calculator/domain/errors/calculation_error.dart';
import 'package:test/test.dart';

void main() {
  group('PipeCatalogV1_3', () {
    late PipeCatalogV1_3 catalog;

    setUp(() async {
      // Создаём тестовый каталог с минимальными данными
      final baseCatalog = PipeCatalog({
        PipeKey(
          material: PipeMaterial.steel,
          nominalInch: 2.0,
          schedule: PipeSchedule.schedule40,
        ): PipeStandardEntry(
          nominalInch: 2.0,
          outerDiameter_m: 0.0603,
          innerDiameter_m: 0.0525,
          thickness_m: 0.0039,
          weightPerMeter_kg: 2.5,
          innerArea_m2: 0.00216,
        ),
        PipeKey(
          material: PipeMaterial.pvc,
          nominalInch: 2.0,
          schedule: PipeSchedule.schedule40,
        ): PipeStandardEntry(
          nominalInch: 2.0,
          outerDiameter_m: 0.060,
          innerDiameter_m: 0.054,
          thickness_m: 0.003,
          weightPerMeter_kg: 0.5,
          innerArea_m2: 0.00229,
        ),
      });

      catalog = PipeCatalogV1_3(baseCatalog);
    });

    test('find returns correct pipe spec for steel', () {
      final spec = catalog.find(
        material: PipeMaterial.steel,
        nominalInch: 2.0,
      );

      expect(spec.material, PipeMaterial.steel);
      expect(spec.nominalInch, 2.0);
      expect(spec.innerDiameter_m, closeTo(0.0525, 1e-6));
      expect(spec.outerDiameter_m, closeTo(0.0603, 1e-6));
      expect(spec.roughness_m, Roughness.steel);
    });

    test('find returns correct pipe spec for PVC', () {
      final spec = catalog.find(
        material: PipeMaterial.pvc,
        nominalInch: 2.0,
      );

      expect(spec.material, PipeMaterial.pvc);
      expect(spec.nominalInch, 2.0);
      expect(spec.innerDiameter_m, closeTo(0.054, 1e-6));
      expect(spec.outerDiameter_m, closeTo(0.060, 1e-6));
      expect(spec.roughness_m, Roughness.pvc);
    });

    test('find throws CalculationError for non-existent pipe', () {
      expect(
        () => catalog.find(
          material: PipeMaterial.steel,
          nominalInch: 10.0,
        ),
        throwsA(isA<CalculationError>()),
      );
    });

    test('getAvailableMaterials returns correct list', () {
      final materials = catalog.getAvailableMaterials();
      expect(materials, contains(PipeMaterial.steel));
      expect(materials, contains(PipeMaterial.pvc));
    });

    test('getAvailableSizes returns correct sizes for material', () {
      final sizes = catalog.getAvailableSizes(PipeMaterial.steel);
      expect(sizes, contains(2.0));
    });
  });

  group('PipeSpec', () {
    test('fromCatalogEntry sets correct roughness for steel', () {
      final entry = PipeStandardEntry(
        nominalInch: 2.0,
        outerDiameter_m: 0.0603,
        innerDiameter_m: 0.0525,
        thickness_m: 0.0039,
        weightPerMeter_kg: 2.5,
        innerArea_m2: 0.00216,
      );

      final spec = PipeSpec.fromCatalogEntry(
        material: PipeMaterial.steel,
        entry: entry,
      );

      expect(spec.roughness_m, Roughness.steel);
      expect(spec.innerDiameter_m, entry.innerDiameter_m);
    });

    test('fromCatalogEntry sets correct roughness for PVC', () {
      final entry = PipeStandardEntry(
        nominalInch: 2.0,
        outerDiameter_m: 0.060,
        innerDiameter_m: 0.054,
        thickness_m: 0.003,
        weightPerMeter_kg: 0.5,
        innerArea_m2: 0.00229,
      );

      final spec = PipeSpec.fromCatalogEntry(
        material: PipeMaterial.pvc,
        entry: entry,
      );

      expect(spec.roughness_m, Roughness.pvc);
    });
  });
}
