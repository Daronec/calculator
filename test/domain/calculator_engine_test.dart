import 'dart:math' as math;
import 'package:test/test.dart';

import 'package:calc/features/calculator/domain/calculator_engine.dart';
import 'package:calc/features/calculator/domain/errors/calculation_error.dart';

void main() {
  late CalculatorEngine engine;

  setUp(() {
    engine = CalculatorEngine();
  });

  group('Pipe Volume', () {
    test('Pipe volume calculation', () {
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
      expect(result.valueSI, closeTo(0.078539816, 1e-9));
      expect(result.type, CalculationType.pipeVolume);
      expect(result.derived['radius_m'], closeTo(0.05, 1e-9));
      expect(result.derived['length_m'], 10.0);
      expect(result.derived['innerDiameter_m'], 0.1);
    });
  });

  group('Pipe Bend', () {
    test('Pipe bend length 90 degrees', () {
      final input = CalculationInput(
        type: CalculationType.pipeBend,
        valueSI: 0,
        params: {
          'centerRadius_m': 1.5,
          'angle_rad': math.pi / 2,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.valueSI, closeTo(2.35619449, 1e-9));
      expect(result.type, CalculationType.pipeBend);
      expect(result.derived['centerRadius_m'], 1.5);
      expect(result.derived['angle_rad'], math.pi / 2);
    });

    test('Pipe bend length 45 degrees', () {
      final input = CalculationInput(
        type: CalculationType.pipeBend,
        valueSI: 0,
        params: {
          'centerRadius_m': 1.0,
          'angle_rad': math.pi / 4,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.valueSI, closeTo(0.785398163, 1e-9));
      expect(result.type, CalculationType.pipeBend);
    });
  });

  group('Flow Velocity', () {
    test('Flow velocity calculation', () {
      final input = CalculationInput(
        type: CalculationType.flowVelocity,
        valueSI: 0,
        params: {
          'flow_m3s': 0.01,
          'innerDiameter_m': 0.1,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.valueSI, closeTo(1.273239545, 1e-9));
      expect(result.type, CalculationType.flowVelocity);
      expect(result.derived['area_m2'], closeTo(0.007853981633974483, 1e-9));
      expect(result.derived['flow_m3s'], 0.01);
      expect(result.derived['innerDiameter_m'], 0.1);
    });

    test('Flow velocity returns failure on zero diameter', () {
      final input = CalculationInput(
        type: CalculationType.flowVelocity,
        valueSI: 0,
        params: {
          'flow_m3s': 0.01,
          'innerDiameter_m': 0.0,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
    });

    test('Flow velocity returns failure on negative diameter', () {
      final input = CalculationInput(
        type: CalculationType.flowVelocity,
        valueSI: 0,
        params: {
          'flow_m3s': 0.01,
          'innerDiameter_m': -0.1,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
    });
  });

  group('Reynolds Number', () {
    test('Reynolds number calculation', () {
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 1.0,
          'diameter_m': 0.1,
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.valueSI, closeTo(100000, 1e-6));
      expect(result.type, CalculationType.reynolds);
      expect(result.derived['velocity_ms'], 1.0);
      expect(result.derived['diameter_m'], 0.1);
      expect(result.derived['kinematicViscosity_m2s'], 1e-6);
      // v1.2: Проверяем, что режим течения определен (turbulent для Re = 100000)
      expect(result.derived['regime'], 1.0); // 1 = turbulent
    });

    test('Reynolds number calculation - laminar flow', () {
      // Ламинарное течение: Re < 2300
      // Используем низкую скорость для получения Re < 2300
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 0.01, // низкая скорость
          'diameter_m': 0.1,
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result = engine.calculate(input);

      // Re = 0.01 * 0.1 / 1e-6 = 1000 (ламинарное)
      expect(result.isSuccess, true);
      expect(result.valueSI, closeTo(1000.0, 1e-6));
      expect(result.type, CalculationType.reynolds);
      // v1.2: Проверяем, что режим течения определен как ламинарный
      expect(result.derived['regime'], 0.0); // 0 = laminar
    });

    test('Reynolds number returns failure on zero diameter', () {
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 1.0,
          'diameter_m': 0.0,
          'kinematicViscosity_m2s': 1e-6,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
    });

    test('Reynolds number returns failure on zero viscosity', () {
      final input = CalculationInput(
        type: CalculationType.reynolds,
        valueSI: 0,
        params: {
          'velocity_ms': 1.0,
          'diameter_m': 0.1,
          'kinematicViscosity_m2s': 0.0,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
    });
  });

  group('Pressure Loss (Darcy-Weisbach)', () {
    test('Pressure loss Darcy-Weisbach (automatic friction factor)', () {
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          // v1.2: frictionFactor больше не обязателен - вычисляется автоматически
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
          'kinematicViscosity_m2s': 1e-6, // явно задаём вязкость для точности
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.type, CalculationType.pressureLoss);
      
      // v1.2: Проверяем, что коэффициент трения вычислен автоматически
      expect(result.derived['f'], isNotNull);
      expect(result.derived['f']!, greaterThan(0.0));
      expect(result.derived['f']!, lessThan(1.0));
      
      // Проверяем, что число Рейнольдса и режим течения определены
      expect(result.derived['Re'], isNotNull);
      expect(result.derived['regime'], isNotNull);
      
      // Для данных параметров (v=1 м/с, D=0.1 м, ν=1e-6 м²/с) Re = 100000 (turbulent)
      expect(result.derived['Re']!, closeTo(100000.0, 1.0));
      expect(result.derived['regime'], 1.0); // 1 = turbulent
      
      // Проверяем, что результат расчёта корректен
      // Для Re = 100000, D = 0.1 м, ε = 0.000045 м (сталь по умолчанию)
      // f ≈ 0.018-0.022 (Swamee–Jain)
      // ΔP = f * (L/D) * (ρ * v² / 2) ≈ 0.02 * 100 * 500 ≈ 1000 Па
      expect(result.valueSI, greaterThan(800.0)); // допуск для автоматического f
      expect(result.valueSI, lessThan(1200.0));
      
      // Проверяем остальные параметры
      expect(result.derived['length_m'], 10.0);
      expect(result.derived['diameter_m'], 0.1);
      expect(result.derived['density_kgm3'], 1000.0);
      expect(result.derived['velocity_ms'], 1.0);
      expect(result.derived['roughness_m'], isNotNull);
      
      // v1.2: Проверяем новые derived параметры для local losses
      expect(result.derived['k_sum'], isNotNull);
      expect(result.derived['k_sum']!, 0.0); // по умолчанию нет местных сопротивлений
      expect(result.derived['dp_dynamic'], isNotNull);
      expect(result.derived['dp_local'], isNotNull);
      expect(result.derived['dp_local']!, 0.0); // нет местных потерь при kSum = 0
      // Суммарные потери равны динамическим (так как нет местных)
      expect(
        result.valueSI!,
        closeTo(result.derived['dp_dynamic']!, 1e-6),
      );
    });

    test('Pressure loss returns failure on zero diameter', () {
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          // v1.2: frictionFactor больше не обязателен
          'length_m': 10.0,
          'diameter_m': 0.0,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
    });

    test('Pressure loss returns failure on zero density', () {
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          // v1.2: frictionFactor больше не обязателен
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 0.0,
          'velocity_ms': 1.0,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
    });

    test('Pressure loss with local losses (K-factor)', () {
      // v1.2: Тест с местными сопротивлениями
      final input = CalculationInput(
        type: CalculationType.pressureLoss,
        valueSI: 0,
        params: {
          'length_m': 10.0,
          'diameter_m': 0.1,
          'density_kgm3': 1000.0,
          'velocity_ms': 1.0,
          'kinematicViscosity_m2s': 1e-6,
          'k_sum': 0.3, // местное сопротивление (например, 90° elbow)
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.type, CalculationType.pressureLoss);
      
      // Проверяем, что местные потери рассчитаны
      expect(result.derived['k_sum'], closeTo(0.3, 1e-6));
      expect(result.derived['dp_local'], isNotNull);
      expect(result.derived['dp_local']!, greaterThan(0.0));
      
      // ΔP_local = 0.3 * (1000 * 1² / 2) = 150 Па
      expect(result.derived['dp_local']!, closeTo(150.0, 1e-6));
      
      // Суммарные потери должны быть больше динамических
      expect(result.valueSI!, greaterThan(result.derived['dp_dynamic']!));
      
      // Проверяем, что суммарные потери = динамические + местные
      final expectedTotal =
          result.derived['dp_dynamic']! + result.derived['dp_local']!;
      expect(result.valueSI!, closeTo(expectedTotal, 1e-6));
    });
  });

  group('Simple Calculation', () {
    test('Simple calculation returns input value', () {
      final input = CalculationInput(
        type: CalculationType.simple,
        valueSI: 42.0,
        params: {},
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, true);
      expect(result.valueSI, 42.0);
      expect(result.type, CalculationType.simple);
    });
  });

  group('Error Handling (v1.1)', () {
    test('Engine returns failure on invalid input (zero diameter)', () {
      final input = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0,
          'length_m': 10,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
      expect(result.error!.message, contains('Inner diameter'));
    });

    test('Engine returns failure on negative length', () {
      final input = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': -10,
        },
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
      expect(result.error!.message, contains('Length'));
    });

    test('Engine returns failure on unsupported CalculationType', () {
      final input = CalculationInput(
        type: CalculationType.special,
        valueSI: 0,
        params: {},
      );

      final result = engine.calculate(input);

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.error, isA<CalculationError>());
      expect(result.valueSI, isNull);
      expect(result.error!.message.toLowerCase(), contains('not supported'));
    });
  });
}
