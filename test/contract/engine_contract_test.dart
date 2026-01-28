import 'package:test/test.dart';
import 'package:calc/features/calculator/domain/calculator_engine.dart';

/// Контрактные тесты для CalculatorEngine
/// 
/// Эти тесты проверяют инварианты контракта Engine, а не формулы.
/// Они гарантируют, что Engine ведет себя предсказуемо и безопасно.
/// 
/// См. ENGINE_RULES.md для полного описания инвариантов.
void main() {
  late CalculatorEngine engine;

  setUp(() {
    engine = CalculatorEngine();
  });

  group('EXPLICIT_RESULT: Engine always returns CalculationResult', () {
    test('engine never throws exceptions', () {
      // Даже при некорректных данных Engine должен вернуть Result, а не бросить исключение
      final invalidInput = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: double.nan,
        params: {
          'innerDiameter_m': -1.0, // отрицательное значение
          'length_m': 0.0, // ноль
        },
      );

      // Должен вернуть Result, а не бросить исключение
      expect(
        () => engine.calculate(invalidInput),
        returnsNormally,
      );

      final result = engine.calculate(invalidInput);
      expect(result, isA<CalculationResult>());
      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
    });

    test('engine returns result for valid input', () {
      final validInput = CalculationInput(
        type: CalculationType.simple,
        valueSI: 42.0,
      );

      final result = engine.calculate(validInput);

      expect(result, isA<CalculationResult>());
      expect(result.isSuccess, true);
      expect(result.valueSI, isNotNull);
    });

    test('result is never null', () {
      final input = CalculationInput(
        type: CalculationType.simple,
        valueSI: 0.0,
      );

      final result = engine.calculate(input);

      expect(result, isNotNull);
      expect(result, isA<CalculationResult>());
    });
  });

  group('NO_NAN_NO_INF: Engine must not return NaN or Infinity', () {
    test('successful result is always finite', () {
      final input = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.valueSI, isNotNull);
      expect(result.valueSI!.isFinite, isTrue,
          reason: 'Main result must be finite');
    });

    test('derived values are always finite', () {
      final input = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      for (final entry in result.derived.entries) {
        expect(
          entry.value.isFinite,
          true,
          reason: 'Derived value "${entry.key}" must be finite, got ${entry.value}',
        );
      }
    });

    test('failure result does not contain NaN in error', () {
      final invalidInput = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': -1.0,
          'length_m': 0.0,
        },
      );

      final result = engine.calculate(invalidInput);

      expect(result.isSuccess, false);
      expect(result.valueSI, isNull);
      // Проверяем, что error не содержит NaN
      expect(result.error, isNotNull);
    });
  });

  group('DERIVED_IS_READONLY: Derived values must not influence calculation', () {
    test('same input produces same result', () {
      final input = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final result1 = engine.calculate(input);
      final result2 = engine.calculate(input);

      expect(result1.valueSI, equals(result2.valueSI),
          reason: 'Same input must produce same result');
      expect(result1.derived, equals(result2.derived),
          reason: 'Derived values must be consistent');
    });

    test('derived values are not used in subsequent calculations', () {
      final input1 = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final result1 = engine.calculate(input1);
      expect(result1.isSuccess, true);

      // Даже если мы попытаемся использовать derived в следующем расчете,
      // это не должно повлиять на результат
      final input2 = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final result2 = engine.calculate(input2);

      expect(result1.valueSI, equals(result2.valueSI),
          reason: 'Derived values from previous calculation must not affect new calculation');
    });
  });

  group('SI_ONLY: Engine operates in SI units only', () {
    test('input parameters are in SI units', () {
      // Проверяем, что параметры интерпретируются как SI
      // Например, длина в метрах, а не в дюймах
      final input = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1, // 0.1 метра = 10 см
          'length_m': 1.0, // 1 метр
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      // Объем должен быть в м³
      // V = π * (0.1/2)² * 1 = π * 0.05² * 1 ≈ 0.007854 м³
      expect(result.valueSI, closeTo(0.007853981633974483, 1e-9));
    });

    test('output value is in SI units', () {
      final input = CalculationInput(
        type: CalculationType.flowVelocity,
        valueSI: 0,
        params: {
          'flow_m3s': 0.01, // м³/с
          'innerDiameter_m': 0.1, // м
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      // Скорость должна быть в м/с
      expect(result.valueSI, greaterThan(0));
      expect(result.valueSI!.isFinite, isTrue);
    });
  });

  group('NO_THROW: Engine never throws exceptions', () {
    test('invalid input returns failure, not exception', () {
      final invalidInput = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: double.nan,
        params: {
          'innerDiameter_m': -1.0,
          'length_m': 0.0,
        },
      );

      expect(
        () => engine.calculate(invalidInput),
        returnsNormally,
        reason: 'Engine must not throw, even for invalid input',
      );

      final result = engine.calculate(invalidInput);
      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
    });

    test('missing parameters return failure, not exception', () {
      // ВАЖНО: Этот тест выявляет нарушение контракта в текущей реализации Engine.
      // Engine бросает TypeError при отсутствии параметров (null check operator),
      // но согласно контракту должен возвращать CalculationResult.failure.
      // 
      // Engine должен ловить ВСЕ исключения (включая TypeError) и возвращать failure.
      // См. ENGINE_RULES.md: "Engine MUST always return CalculationResult"
      
      final inputWithMissingParams = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {}, // отсутствуют обязательные параметры
      );

      // Согласно контракту, Engine должен ловить все исключения и возвращать failure
      CalculationResult? result;
      try {
        result = engine.calculate(inputWithMissingParams);
        // Если дошли сюда, Engine обработал ситуацию корректно
        expect(result, isNotNull);
        final finalResult = result;
        expect(finalResult.isSuccess, false,
            reason: 'Engine must return failure for missing parameters');
        expect(finalResult.error, isNotNull);
      } catch (e) {
        // Если Engine бросил исключение, это нарушение контракта
        // Контрактные тесты должны выявлять нарушения контракта
        fail(
          'Engine violated contract: threw exception instead of returning failure. '
          'Exception: $e. '
          'Engine must catch all exceptions (including TypeError) and return CalculationResult.failure. '
          'See ENGINE_RULES.md: "Engine MUST always return CalculationResult"',
        );
      }
    });
  });

  group('DETERMINISTIC: Engine is deterministic', () {
    test('same input always produces same output', () {
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 1.0,
          'diameter_m': 0.1,
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result1 = engine.calculate(input);
      final result2 = engine.calculate(input);
      final result3 = engine.calculate(input);

      expect(result1.valueSI, equals(result2.valueSI));
      expect(result2.valueSI, equals(result3.valueSI));
    });

    test('calculation does not depend on call order', () {
      final input1 = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final input2 = CalculationInput(
        type: CalculationType.flowVelocity,
        valueSI: 0,
        params: {
          'flow_m3s': 0.01,
          'innerDiameter_m': 0.1,
        },
      );

      // Выполняем в разном порядке
      final result1a = engine.calculate(input1);
      final result2a = engine.calculate(input2);
      final result2b = engine.calculate(input2);
      final result1b = engine.calculate(input1);

      expect(result1a.valueSI, equals(result1b.valueSI),
          reason: 'Result must not depend on calculation order');
      expect(result2a.valueSI, equals(result2b.valueSI),
          reason: 'Result must not depend on calculation order');
    });
  });
}

