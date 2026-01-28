import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/temperature.dart';
import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TokenController - Temperature Units', () {
    late TokenController controller;

    setUp(() {
      controller = TokenController();
    });

    test('applyUnit converts temperature correctly', () {
      // 0 °C в Кельвинах = 273.15 K
      controller.pushNumber(273.15); // базовое значение в Кельвинах
      controller.setDisplayUnit(TemperatureUnits.celsius);

      // Применяем конверсию °C → °F
      controller.applyUnit(TemperatureUnits.celsius, TemperatureUnits.fahrenheit);

      // Значение должно остаться в базовых единицах (Кельвинах)
      final current = controller.currentValue;
      expect(current, isNotNull);
      expect(current!, closeTo(273.15, 1e-9));

      // Display unit обновлен
      expect(controller.displayUnit, TemperatureUnits.fahrenheit);
    });

    test('applyUnit temperature chain: °C → °F → K → °C', () {
      // 0 °C = 273.15 K
      controller.pushNumber(273.15);
      controller.setDisplayUnit(TemperatureUnits.celsius);

      controller.applyUnit(TemperatureUnits.celsius, TemperatureUnits.fahrenheit);
      controller.applyUnit(TemperatureUnits.fahrenheit, TemperatureUnits.kelvin);
      controller.applyUnit(TemperatureUnits.kelvin, TemperatureUnits.celsius);

      // Значение остается в базовых единицах (Кельвинах)
      final current = controller.currentValue;
      expect(current, isNotNull);
      expect(current!, closeTo(273.15, 1e-9));

      // Display unit обновлен на последнюю единицу
      expect(controller.displayUnit, TemperatureUnits.celsius);
    });

    test('applyUnit throws on mixing temperature with length', () {
      controller.pushNumber(273.15);
      controller.setDisplayUnit(TemperatureUnits.celsius);

      expect(
        () => controller.applyUnit(
          TemperatureUnits.celsius,
          LengthUnits.meter,
        ),
        throwsStateError,
      );
    });

    test('memory stores base value for temperature', () {
      // 0 °C = 273.15 K
      controller.pushNumber(273.15);
      controller.setDisplayUnit(TemperatureUnits.celsius);
      controller.applyUnit(TemperatureUnits.celsius, TemperatureUnits.fahrenheit);
      controller.handleMemory('M+');

      // Memory должна хранить базовое значение (273.15 K)
      expect(controller.memory.value, closeTo(273.15, 1e-9));

      // При MR должно вставиться базовое значение
      controller.clear();
      controller.handleMemory('MR');
      expect(controller.currentValue, closeTo(273.15, 1e-9));
    });

    test('temperature display unit is visual only', () {
      // 0 °C = 273.15 K, 100 °C = 373.15 K
      controller.pushNumber(273.15); // 0 °C
      controller.setDisplayUnit(TemperatureUnits.celsius);

      controller.pushOperator(CalcOperator.add);
      controller.pushNumber(100.0); // 100 K в базовых единицах

      final result = controller.calculate();
      // 273.15 K + 100 K = 373.15 K (всегда в базовых единицах)
      expect(result, closeTo(373.15, 1e-9));
    });
  });
}
