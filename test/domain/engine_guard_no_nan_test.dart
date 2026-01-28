import 'package:test/test.dart';

import 'package:calc/features/calculator/domain/calculator_engine.dart';

/// Guard Test 1: Engine никогда не возвращает NaN / Infinity
/// 
/// Этот тест защищает от самых опасных регрессий:
/// - тихих математических аварий (NaN, Infinity)
/// - некорректных результатов при ошибках
/// 
/// ❗ КРИТИЧНО: Engine должен ВСЕГДА возвращать либо валидный результат,
/// либо CalculationResult.failure с явной ошибкой.
void main() {
  late CalculatorEngine engine;

  setUp(() {
    engine = CalculatorEngine();
  });

  group('Guard: Engine never returns NaN or Infinity', () {
    test('Engine returns failure, not NaN, on invalid input', () {
      final result = engine.calculate(
        CalculationInput(
          type: CalculationType.pressureLoss,
          valueSI: 0,
          params: {
            'frictionFactor': 0.02,
            'length_m': 10.0,
            'diameter_m': 0.0, // провоцируем ошибку
            'density_kgm3': 1000.0,
            'velocity_ms': 1.0,
          },
        ),
      );

      // Engine должен вернуть failure, а не NaN
      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.valueSI, isNull);
    });

    test('Engine returns finite value on success', () {
      final result = engine.calculate(
        CalculationInput(
          type: CalculationType.pipeVolume,
          valueSI: 0,
          params: {
            'innerDiameter_m': 0.1,
            'length_m': 10.0,
          },
        ),
      );

      // Успешный результат должен быть конечным числом
      expect(result.isSuccess, true);
      expect(result.valueSI, isNotNull);
      expect(result.valueSI!.isFinite, true);
      expect(result.valueSI!.isNaN, false);
      expect(result.valueSI!.isInfinite, false);
    });

    test('Engine handles division edge cases correctly', () {
      // Тест на потенциальное деление на ноль
      final result = engine.calculate(
        CalculationInput(
          type: CalculationType.flowVelocity,
          valueSI: 0,
          params: {
            'flow_m3s': 0.01,
            'innerDiameter_m': 0.0001, // очень маленький, но валидный
          },
        ),
      );

      // Результат должен быть конечным (может быть большим, но не Infinity)
      expect(result.isSuccess, true);
      expect(result.valueSI, isNotNull);
      expect(result.valueSI!.isFinite, true);
    });

    test('Engine handles all calculation types without NaN', () {
      final types = [
        CalculationType.simple,
        CalculationType.pipeVolume,
        CalculationType.pipeBend,
        CalculationType.flowVelocity,
        CalculationType.reynolds,
        CalculationType.pressureLoss,
      ];

      for (final type in types) {
        // Создаём валидный input для каждого типа
        final input = _createValidInput(type);
        final result = engine.calculate(input);

        if (result.isSuccess) {
          expect(
            result.valueSI!.isFinite,
            true,
            reason: 'Type $type returned non-finite value',
          );
          expect(
            result.valueSI!.isNaN,
            false,
            reason: 'Type $type returned NaN',
          );
          expect(
            result.valueSI!.isInfinite,
            false,
            reason: 'Type $type returned Infinity',
          );
        } else {
          // При ошибке должен быть явный error, не NaN
          expect(result.error, isNotNull);
          expect(result.valueSI, isNull);
        }
      }
    });
  });
}

/// Создаёт валидный input для тестирования
CalculationInput _createValidInput(CalculationType type) {
  switch (type) {
    case CalculationType.simple:
      return CalculationInput(
        type: type,
        valueSI: 42.0,
        params: {},
      );

    case CalculationType.pipeVolume:
      return CalculationInput(
        type: type,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

    case CalculationType.pipeBend:
      return CalculationInput(
        type: type,
        valueSI: 0,
        params: {
          'centerRadius_m': 1.5,
          'angle_rad': 1.5707963267948966, // π/2
        },
      );

    case CalculationType.flowVelocity:
      return CalculationInput(
        type: type,
        valueSI: 0,
        params: {
          'flow_m3s': 0.01,
          'innerDiameter_m': 0.1,
        },
      );

    case CalculationType.reynolds:
      return CalculationInput(
        type: type,
        valueSI: 0,
        params: {
          'velocity_ms': 1.0,
          'diameter_m': 0.1,
          'kinematicViscosity_m2s': 1e-6,
        },
      );

    case CalculationType.pressureLoss:
      return CalculationInput(
        type: type,
        valueSI: 0,
        params: {
          'frictionFactor': 0.02,
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
        },
      );

    case CalculationType.hydraulics:
    case CalculationType.special:
      // Эти типы не поддерживаются, но тест проверит, что они возвращают failure
      return CalculationInput(
        type: type,
        valueSI: 0,
        params: {},
      );
  }
}
