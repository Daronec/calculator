import 'package:calc/features/calculator/data/fittings_catalog_data.dart';
import 'package:calc/features/calculator/domain/errors/calculation_error.dart';
import 'package:calc/features/calculator/domain/fittings/fitting_spec.dart';
import 'package:test/test.dart';

void main() {
  group('FittingsCatalog', () {
    test('find returns correct fitting for elbow 90 long radius', () {
      final fitting = fittingsCatalog.find(
        type: 'elbow',
        variant: 'long_radius',
        angleDeg: 90,
      );

      expect(fitting.type, 'elbow');
      expect(fitting.variant, 'long_radius');
      expect(fitting.angleDeg, 90);
      expect(fitting.k, closeTo(0.3, 1e-9));
    });

    test('find returns correct fitting for elbow 45 long radius', () {
      final fitting = fittingsCatalog.find(
        type: 'elbow',
        variant: 'long_radius',
        angleDeg: 45,
      );

      expect(fitting.type, 'elbow');
      expect(fitting.variant, 'long_radius');
      expect(fitting.angleDeg, 45);
      expect(fitting.k, closeTo(0.2, 1e-9));
    });

    test('find returns correct fitting for tee through', () {
      final fitting = fittingsCatalog.find(
        type: 'tee',
        variant: 'through',
        angleDeg: null,
      );

      expect(fitting.type, 'tee');
      expect(fitting.variant, 'through');
      expect(fitting.angleDeg, isNull);
      expect(fitting.k, closeTo(0.6, 1e-9));
    });

    test('find returns correct fitting for valve ball_open', () {
      final fitting = fittingsCatalog.find(
        type: 'valve',
        variant: 'ball_open',
        angleDeg: null,
      );

      expect(fitting.type, 'valve');
      expect(fitting.variant, 'ball_open');
      expect(fitting.k, closeTo(0.05, 1e-9));
    });

    test('find throws CalculationError for non-existent fitting', () {
      expect(
        () => fittingsCatalog.find(
          type: 'elbow',
          variant: 'long_radius',
          angleDeg: 180, // Не существует
        ),
        throwsA(isA<CalculationError>()),
      );
    });

    test('listByType returns all fittings of given type', () {
      final elbows = fittingsCatalog.listByType('elbow');
      expect(elbows.length, 4); // 90° long/short, 45° long/short
      expect(elbows.every((e) => e.type == 'elbow'), true);
    });

    test('getAvailableTypes returns all types', () {
      final types = fittingsCatalog.getAvailableTypes();
      expect(types, contains('elbow'));
      expect(types, contains('tee'));
      expect(types, contains('valve'));
      expect(types, contains('entrance'));
      expect(types, contains('exit'));
    });
  });

  group('FittingSpec', () {
    test('toLocalLoss creates correct LocalLoss with angle', () {
      const fitting = FittingSpec(
        type: 'elbow',
        variant: 'long_radius',
        angleDeg: 90,
        k: 0.3,
      );

      final localLoss = fitting.toLocalLoss();

      expect(localLoss.name, contains('elbow'));
      expect(localLoss.name, contains('long_radius'));
      expect(localLoss.name, contains('90°'));
      expect(localLoss.k, 0.3);
    });

    test('toLocalLoss creates correct LocalLoss without angle', () {
      const fitting = FittingSpec(
        type: 'tee',
        variant: 'through',
        angleDeg: null,
        k: 0.6,
      );

      final localLoss = fitting.toLocalLoss();

      expect(localLoss.name, contains('tee'));
      expect(localLoss.name, contains('through'));
      expect(localLoss.name, isNot(contains('°')));
      expect(localLoss.k, 0.6);
    });
  });
}
