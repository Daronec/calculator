import 'package:test/test.dart';
import 'package:calc/features/calculator/domain/calculator_engine.dart';

/// Тесты причинно-следственных инвариантов Engine (E9)
/// 
/// Эти тесты проверяют формальные законы физики и архитектуры,
/// определенные в contracts/calculator_engine.yaml (causal_rules).
/// 
/// См. ENGINE_RULES.md для полного описания инвариантов.
void main() {
  late CalculatorEngine engine;

  setUp(() {
    engine = CalculatorEngine();
  });

  group('RESULT_DEPENDS_ONLY_ON_INPUT', () {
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
      final result3 = engine.calculate(input);

      expect(result1.valueSI, equals(result2.valueSI),
          reason: 'Same input must produce same result (1st vs 2nd)');
      expect(result2.valueSI, equals(result3.valueSI),
          reason: 'Same input must produce same result (2nd vs 3rd)');
    });

    test('result does not depend on call order', () {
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
      final r1a = engine.calculate(input1);
      final r2a = engine.calculate(input2);
      final r2b = engine.calculate(input2);
      final r1b = engine.calculate(input1);

      expect(r1a.valueSI, equals(r1b.valueSI),
          reason: 'Result must not depend on calculation order');
      expect(r2a.valueSI, equals(r2b.valueSI),
          reason: 'Result must not depend on calculation order');
    });

    test('result does not depend on previous calculations', () {
      // Выполняем несколько разных расчетов
      final input1 = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final input2 = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 1.0,
          'diameter_m': 0.1,
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      // Первая серия расчетов
      final r1_1 = engine.calculate(input1);
      final r2_1 = engine.calculate(input2);

      // Создаем новый engine для "чистого" расчета
      final cleanEngine = CalculatorEngine();
      final r1_2 = cleanEngine.calculate(input1);
      final r2_2 = cleanEngine.calculate(input2);

      // Результаты должны быть одинаковыми
      expect(r1_1.valueSI, equals(r1_2.valueSI),
          reason: 'Result must not depend on previous calculations');
      expect(r2_1.valueSI, equals(r2_2.valueSI),
          reason: 'Result must not depend on previous calculations');
    });
  });

  group('DERIVED_DOES_NOT_AFFECT_RESULT', () {
    test('derived values are not used in subsequent calculations', () {
      final input = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final result1 = engine.calculate(input);
      expect(result1.isSuccess, true);
      expect(result1.derived.isNotEmpty, true);

      // Выполняем тот же расчет снова
      final result2 = engine.calculate(input);

      // Результаты должны быть одинаковыми, независимо от derived
      expect(result1.valueSI, equals(result2.valueSI),
          reason: 'Derived values from previous calculation must not affect new calculation');
    });

    test('multiple calculations with same input produce same result', () {
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
        },
      );

      final results = <double>[];
      for (int i = 0; i < 5; i++) {
        final result = engine.calculate(input);
        expect(result.isSuccess, true);
        results.add(result.valueSI!);
      }

      // Все результаты должны быть одинаковыми
      for (int i = 1; i < results.length; i++) {
        expect(results[i], equals(results[0]),
            reason: 'Result $i must equal result 0');
      }
    });
  });

  group('FLOW_REGIME_DETERMINED_BY_RE', () {
    test('laminar flow when Re < 2300', () {
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 0.1, // низкая скорость
          'diameter_m': 0.01, // малый диаметр
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);
      
      final re = result.valueSI!;
      expect(re, lessThan(2300.0),
          reason: 'Reynolds number should be < 2300 for laminar flow');

      // Проверяем, что режим течения в derived соответствует
      final regime = result.derived['regime'];
      expect(regime, equals(0.0),
          reason: 'Flow regime should be laminar (0.0) when Re < 2300');
    });

    test('turbulent flow when Re >= 2300', () {
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 1.0, // высокая скорость
          'diameter_m': 0.1, // большой диаметр
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);
      
      final re = result.valueSI!;
      expect(re, greaterThanOrEqualTo(2300.0),
          reason: 'Reynolds number should be >= 2300 for turbulent flow');

      // Проверяем, что режим течения в derived соответствует
      final regime = result.derived['regime'];
      expect(regime, equals(1.0),
          reason: 'Flow regime should be turbulent (1.0) when Re >= 2300');
    });
  });

  group('TURBULENT_FLOW_REQUIRES_FRICTION_FACTOR', () {
    test('friction factor is computed for turbulent flow', () {
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 2.0, // высокая скорость для турбулентного режима
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);

      // Проверяем, что коэффициент трения вычислен
      final frictionFactor = result.derived['f'];
      expect(frictionFactor, isNotNull,
          reason: 'Friction factor must be computed for pressure loss calculation');
      expect(frictionFactor, greaterThan(0),
          reason: 'Friction factor must be positive');

      // Проверяем, что режим течения турбулентный
      final regime = result.derived['regime'];
      expect(regime, equals(1.0),
          reason: 'Flow regime should be turbulent for high velocity');
    });
  });

  group('LOCAL_LOSSES_REQUIRE_K_SUM', () {
    test('local losses are computed when k_sum is provided', () {
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
          'k_sum': 2.5, // сумма K-факторов
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);

      // Проверяем, что местные потери вычислены
      final localLoss = result.derived['dp_local'];
      expect(localLoss, isNotNull,
          reason: 'Local losses must be computed when k_sum is provided');
      expect(localLoss, greaterThan(0),
          reason: 'Local losses must be positive when k_sum > 0');

      // Проверяем, что k_sum сохранен в derived
      final kSum = result.derived['k_sum'];
      expect(kSum, equals(2.5),
          reason: 'k_sum must be preserved in derived values');
    });

    test('local losses are zero when k_sum is not provided', () {
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
          // k_sum не указан
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);

      // Проверяем, что местные потери равны нулю
      final localLoss = result.derived['dp_local'];
      expect(localLoss, equals(0.0),
          reason: 'Local losses must be zero when k_sum is not provided');
    });
  });

  group('Golden Scenario Tests', () {
    test('LAMINAR_FLOW_SCENARIO', () {
      // Сценарий: ламинарное течение с низким числом Рейнольдса
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 0.05, // низкая скорость
          'diameter_m': 0.01, // малый диаметр
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);

      final re = result.valueSI!;
      expect(re, lessThan(2300.0),
          reason: 'Reynolds number must be < 2300 for laminar flow scenario');

      final regime = result.derived['regime'];
      expect(regime, equals(0.0),
          reason: 'Flow regime must be laminar (0.0)');
    });

    test('TURBULENT_FLOW_SCENARIO', () {
      // Сценарий: турбулентное течение с высоким числом Рейнольдса
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 2.0, // высокая скорость
          'diameter_m': 0.1, // большой диаметр
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);

      final re = result.valueSI!;
      expect(re, greaterThanOrEqualTo(2300.0),
          reason: 'Reynolds number must be >= 2300 for turbulent flow scenario');

      final regime = result.derived['regime'];
      expect(regime, equals(1.0),
          reason: 'Flow regime must be turbulent (1.0)');
    });

    test('PRESSURE_LOSS_WITH_LOCAL_LOSSES_SCENARIO', () {
      // Сценарий: расчет потерь давления с местными потерями
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
          'k_sum': 3.0, // местные сопротивления
        },
      );

      final result = engine.calculate(input);
      expect(result.isSuccess, true);

      // Проверяем, что общие потери = динамические + местные
      final totalLoss = result.valueSI!;
      final dynamicLoss = result.derived['dp_dynamic']!;
      final localLoss = result.derived['dp_local']!;

      expect(totalLoss, closeTo(dynamicLoss + localLoss, 1e-6),
          reason: 'Total pressure loss must equal dynamic + local losses');

      expect(localLoss, greaterThan(0),
          reason: 'Local losses must be positive when k_sum > 0');
    });
  });
}

