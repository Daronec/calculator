import 'package:calc/core/units/quantities/volume.dart';
import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Unit Conversion Mode', () {
    late TokenController controller;

    setUp(() {
      controller = TokenController();
    });

    test('8 gallons → liters conversion', () {
      // 1. Вводим число
      controller.pushNumber(8.0);

      // 2. Устанавливаем единицу измерения (gallons)
      controller.handleUnit(VolumeUnits.gallon);
      expect(controller.displayUnit, VolumeUnits.gallon);
      expect(controller.inputMode, InputMode.normal);

      // 3. Входим в режим конвертации
      controller.enterConversionMode();
      expect(controller.inputMode, InputMode.unitConversion);

      // 4. Выбираем целевую единицу (liters)
      controller.handleUnit(VolumeUnits.liter);

      // 5. Проверяем результат
      // 8 US gallons = 30.283294272 liters (8 * 3.785411784)
      expect(controller.currentValue, closeTo(0.030283294272, 1e-9)); // в базовых единицах (м³)
      expect(controller.displayUnit, VolumeUnits.liter);
      expect(controller.inputMode, InputMode.normal); // Режим должен сброситься

      // Проверяем, что значение в литрах правильное
      final valueInLiters = VolumeUnits.liter.convertFromBase(controller.currentValue!);
      expect(valueInLiters, closeTo(30.283294272, 1e-3));
    });

    test('digits are blocked in conversion mode', () {
      controller.pushNumber(8.0);
      controller.handleUnit(VolumeUnits.gallon);
      controller.enterConversionMode();

      expect(controller.inputMode, InputMode.unitConversion); // Режим должен быть активен

      // Попытка ввести цифру в режиме конвертации
      final tokensBefore = controller.tokens.length;
      controller.pushNumber(5.0);
      final tokensAfter = controller.tokens.length;

      // Цифра не должна быть добавлена
      expect(tokensAfter, equals(tokensBefore));
    });

    test('conversion mode resets after unit selection', () {
      controller.pushNumber(10.0);
      controller.handleUnit(VolumeUnits.gallon);
      controller.enterConversionMode();
      expect(controller.inputMode, InputMode.unitConversion);

      controller.handleUnit(VolumeUnits.liter);
      expect(controller.inputMode, InputMode.normal);
    });

    test('normal mode: unit sets display unit and converts to base', () {
      controller.pushNumber(5.0);
      controller.handleUnit(VolumeUnits.gallon);

      expect(controller.displayUnit, VolumeUnits.gallon);
      expect(controller.inputMode, InputMode.normal);
      // Значение должно быть конвертировано в базовые единицы
      // 5 галлонов = 5 * 0.003785411784 = 0.01892705892 м³
      expect(controller.currentValue, closeTo(0.01892705892, 1e-9));
    });
  });
}

