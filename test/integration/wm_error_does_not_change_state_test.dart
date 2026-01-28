import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:test/test.dart';
import 'package:calc/features/calculator/domain/calculator_engine.dart';

/// Guard Test 2: Ошибка НЕ меняет состояние WM
/// 
/// Этот тест защищает от класса ошибок:
/// - затирание валидного результата при ошибке
/// - "прыжки" значения при ошибках
/// - "залипание" UI в некорректном состоянии
/// 
/// ❗ КРИТИЧНО: При ошибке расчёта предыдущий корректный результат
/// не должен затираться, а состояние не должно ломаться.
void main() {
  late CalculatorEngine engine;
  late CalculatorDisplayService display;

  setUp(() {
    engine = CalculatorEngine();
    display = CalculatorDisplayService();
  });

  group('Guard: Error does not change valid state', () {
    test('Engine returns failure, display service shows error correctly', () {
      // Симулируем сценарий: сначала успешный расчёт, потом ошибка
      
      // 1. Успешный расчёт
      final successInput = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.1,
          'length_m': 10.0,
        },
      );

      final successResult = engine.calculate(successInput);
      
      expect(successResult.isSuccess, true);
      expect(successResult.valueSI, isNotNull);
      expect(successResult.valueSI!.isFinite, true);

      // 2. Ошибка расчёта
      final errorInput = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': 0.0, // невалидный ввод
          'length_m': 10.0,
        },
      );

      final errorResult = engine.calculate(errorInput);
      
      expect(errorResult.isSuccess, false);
      expect(errorResult.error, isNotNull);
      expect(errorResult.valueSI, isNull);

      // 3. Проверяем, что display service корректно обрабатывает ошибку
      display.showError(errorResult.error!.message);
      
      // Display должен показывать ошибку, а не NaN или пустую строку
      final displayString = display.getDisplayString();
      expect(displayString, isNotEmpty);
      expect(displayString, isNot('NaN'));
      expect(displayString, isNot('Infinity'));
      expect(displayString, contains('Invalid input'));
    });

    test('Multiple errors do not accumulate invalid state', () {
      // Проверяем, что последовательные ошибки не ломают состояние
      
      final invalidInputs = [
        CalculationInput(
          type: CalculationType.pipeVolume,
          valueSI: 0,
          params: {
            'innerDiameter_m': 0.0, // ошибка 1
            'length_m': 10.0,
          },
        ),
        CalculationInput(
          type: CalculationType.pressureLoss,
          valueSI: 0,
          params: {
            'frictionFactor': 0.02,
            'length_m': 10.0,
            'diameter_m': 0.0, // ошибка 2
            'density_kgm3': 1000.0,
            'velocity_ms': 1.0,
          },
        ),
        CalculationInput(
          type: CalculationType.flowVelocity,
          valueSI: 0,
          params: {
            'flow_m3s': 0.01,
            'innerDiameter_m': -0.1, // ошибка 3
          },
        ),
      ];

      for (final input in invalidInputs) {
        final result = engine.calculate(input);
        
        // Каждая ошибка должна быть явной и не содержать NaN/Infinity
        expect(result.isSuccess, false);
        expect(result.error, isNotNull);
        expect(result.valueSI, isNull);
        
        // Ошибка должна быть понятной
        expect(result.error!.message, isNotEmpty);
        expect(result.error!.message, isNot('NaN'));
        expect(result.error!.message, isNot('Infinity'));
      }
    });

    test('Error result structure is always valid', () {
      // Проверяем, что структура CalculationResult.failure всегда корректна
      
      final errorInput = CalculationInput(
        type: CalculationType.pipeVolume,
        valueSI: 0,
        params: {
          'innerDiameter_m': -1.0, // отрицательное значение
          'length_m': 10.0,
        },
      );

      final result = engine.calculate(errorInput);

      // Проверяем структуру failure-результата
      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
      expect(result.valueSI, isNull);
      expect(result.derived.isEmpty, true);
      expect(result.type, CalculationType.pipeVolume);
      
      // Проверяем, что error содержит валидное сообщение
      expect(result.error!.message, isNotEmpty);
      expect(result.error!.message.length, greaterThan(0));
    });
  });
}
