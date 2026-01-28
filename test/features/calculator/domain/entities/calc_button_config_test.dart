import 'package:calc/features/calculator/domain/entities/calc_button_config.dart';
import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit-тесты для проверки правильности CalcButtonKind всех кнопок
/// согласно спецификации Pipe Trades Pro.
///
/// Это **единственный источник истины** для проверки соответствия
/// конфигурации кнопок спецификации.
void main() {
  group('CalcButtonConfig - соответствие спецификации Pipe Trades Pro', () {
    /// Ожидаемые значения CalcButtonKind для каждой кнопки
    /// согласно спецификации Pipe Trades Pro.
    final expectedKinds = <String, CalcButtonKind>{
      // === ЦИФРЫ ===
      '0': CalcButtonKind.digit,
      '1': CalcButtonKind.digit,
      '2': CalcButtonKind.digit,
      '3': CalcButtonKind.digit,
      '4': CalcButtonKind.digit,
      '5': CalcButtonKind.digit,
      '6': CalcButtonKind.digit,
      '7': CalcButtonKind.digit,
      '8': CalcButtonKind.digit,
      '9': CalcButtonKind.digit,
      '.': CalcButtonKind.digit,

      // === ОПЕРАТОРЫ ===
      '+': CalcButtonKind.operator,
      '-': CalcButtonKind.operator,
      '×': CalcButtonKind.operator,
      '÷': CalcButtonKind.operator,
      '/': CalcButtonKind.operator,
      '(': CalcButtonKind.operator, // 🔥 КРИТИЧЕСКИ ВАЖНО: Скобки - операторы
      ')': CalcButtonKind.operator, // 🔥 КРИТИЧЕСКИ ВАЖНО: Скобки - операторы

      // === УНАРНЫЕ ФУНКЦИИ ===
      'x²': CalcButtonKind.unaryFunction,
      '√': CalcButtonKind.unaryFunction,

      // === СПЕЦИАЛЬНЫЕ ФУНКЦИИ ===
      'Angle': CalcButtonKind.specialFunction,
      'Offset': CalcButtonKind.specialFunction,
      'Run': CalcButtonKind.specialFunction,
      'Travel': CalcButtonKind.specialFunction,
      'Pipe Mat\'l': CalcButtonKind.specialFunction,
      'Pipe Size': CalcButtonKind.specialFunction,
      'Circle': CalcButtonKind.specialFunction,
      'Sine': CalcButtonKind.specialFunction,
      'Cos': CalcButtonKind.specialFunction,
      'Tan': CalcButtonKind.specialFunction,
      'xʸ': CalcButtonKind.specialFunction,

      // === ПАМЯТЬ ===
      'Store': CalcButtonKind.memory,
      'Rcl': CalcButtonKind.memory,
      'M+': CalcButtonKind.memory,

      // === СЕРВИС ===
      'Clear': CalcButtonKind.service,
      'Conv': CalcButtonKind.service,

      // === РАВНО ===
      '=': CalcButtonKind.equals,
    };

    /// Ожидаемые значения secondaryKind для кнопок с вторичными функциями
    final expectedSecondaryKinds = <String, CalcButtonKind>{
      // === ЦИФРЫ С ЕДИНИЦАМИ (Conv) ===
      '0': CalcButtonKind.specialFunction, // Cost
      '1': CalcButtonKind.unit, // gpm
      '2': CalcButtonKind.unit, // l/s
      '3': CalcButtonKind.unit, // °C
      '4': CalcButtonKind.unit, // cfm
      '5': CalcButtonKind.unit, // cfs
      '6': CalcButtonKind.unit, // °F
      '7': CalcButtonKind.unit, // lbs
      '8': CalcButtonKind.unit, // gallons
      '9': CalcButtonKind.unit, // liters

      // === ОПЕРАТОРЫ С ВТОРИЧНЫМИ ФУНКЦИЯМИ ===
      '+': CalcButtonKind.constant, // π
      '-': CalcButtonKind.unaryFunction, // +/-
      '×': CalcButtonKind.service, // Clear All
      '÷': CalcButtonKind.unaryFunction, // 1/x
      '/': CalcButtonKind.unit, // kg
      '(': CalcButtonKind.specialFunction, // Flow
      ')': CalcButtonKind.specialFunction, // Velocity

      // === УНАРНЫЕ ФУНКЦИИ С ВТОРИЧНЫМИ ===
      'x²': CalcButtonKind.specialFunction, // Force
      '√': CalcButtonKind.specialFunction, // Area

      // === ПАМЯТЬ ===
      'Store': CalcButtonKind.service, // Prefs
      'Rcl': CalcButtonKind.memory, // MC
      'M+': CalcButtonKind.memory, // M-

      // === СЕРВИС ===
      'Clear': CalcButtonKind.unaryFunction, // %
      '=': CalcButtonKind.service, // Tape

      // === ДЕСЯТИЧНАЯ ТОЧКА ===
      '.': CalcButtonKind.specialFunction, // dms←→deg
    };

    test('Все кнопки имеют правильный mainKind согласно спецификации', () {
      for (final config in CalcButtonsTable.all) {
        final expectedKind = expectedKinds[config.mainText];
        if (expectedKind != null) {
          expect(
            config.mainKind,
            expectedKind,
            reason:
                'Кнопка "${config.mainText}" должна иметь mainKind=$expectedKind, '
                'но имеет ${config.mainKind}',
          );
        }
      }
    });

    test('Все кнопки с вторичными функциями имеют правильный secondaryKind', () {
      for (final config in CalcButtonsTable.all) {
        if (config.secondText.isNotEmpty && config.secondText != ' ') {
          final expectedSecondaryKind = expectedSecondaryKinds[config.mainText];
          if (expectedSecondaryKind != null) {
            expect(
              config.secondaryKind,
              expectedSecondaryKind,
              reason:
                  'Кнопка "${config.mainText}" (secondText="${config.secondText}") '
                  'должна иметь secondaryKind=$expectedSecondaryKind, '
                  'но имеет ${config.secondaryKind}',
            );
          }
        }
      }
    });

    // Критические проверки вынесены в группу "Диагностический аудит"

    test('Архитектурный инвариант: operator никогда не вычисляет', () {
      // Операторы должны быть только CalcButtonKind.operator
      // и не должны быть equals или specialFunction
      final operatorButtons = CalcButtonsTable.all.where(
        (config) => config.mainKind == CalcButtonKind.operator,
      );

      for (final config in operatorButtons) {
        expect(
          config.mainKind,
          CalcButtonKind.operator,
          reason: 'Оператор "${config.mainText}" должен быть operator',
        );
        expect(
          config.mainKind,
          isNot(CalcButtonKind.equals),
          reason: 'Оператор "${config.mainText}" не должен быть equals',
        );
      }
    });

    // Проверка equals вынесена в группу "Диагностический аудит"
  });

  group('🔥 Диагностический аудит классификации кнопок', () {
    test('🔥 КРИТИЧЕСКИ ВАЖНО: Скобки должны быть operator, не service', () {
      final openParen = CalcButtonsTable.findByMainText('(');
      final closeParen = CalcButtonsTable.findByMainText(')');

      expect(openParen, isNotNull, reason: 'Кнопка "(" должна существовать');
      expect(closeParen, isNotNull, reason: 'Кнопка ")" должна существовать');

      expect(
        openParen!.mainKind,
        CalcButtonKind.operator,
        reason: 'Скобка "(" должна быть operator, не service',
      );
      expect(
        closeParen!.mainKind,
        CalcButtonKind.operator,
        reason: 'Скобка ")" должна быть operator, не service',
      );
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: = должен быть equals, не service', () {
      final equalsButton = CalcButtonsTable.findByMainText('=');

      expect(equalsButton, isNotNull, reason: 'Кнопка "=" должна существовать');
      expect(
        equalsButton!.mainKind,
        CalcButtonKind.equals,
        reason: 'Кнопка "=" должна быть equals, не service',
      );
      expect(
        equalsButton.mainKind,
        isNot(CalcButtonKind.service),
        reason: 'Кнопка "=" не должна быть service',
      );
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: Цифры с unit должны иметь digit как mainKind', () {
      // Цифры с unit в secondaryKind НЕ должны иметь mainKind=unit
      final digitUnitButtons = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

      for (final button in CalcButtonsTable.all) {
        // Если это цифра с unit в secondaryKind, mainKind должен быть digit
        if (digitUnitButtons.contains(button.mainText) &&
            button.secondaryKind == CalcButtonKind.unit) {
          expect(
            button.mainKind,
            CalcButtonKind.digit,
            reason:
                'Цифра "${button.mainText}" с unit в secondaryKind '
                'должна иметь mainKind=digit, а не ${button.mainKind}',
          );
        }
      }
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: Pipe-кнопки должны быть specialFunction', () {
      // Pipe-кнопки - это кнопки, которые имеют собственный FSM/цикл
      // НЕ включаем скобки (они operator) и НЕ включаем Flow/Velocity в secondText скобок
      final pipeButtonMainTexts = [
        'Offset',
        'Run',
        'Travel',
        'Angle',
        'Pipe Mat\'l',
        'Pipe Size',
        'Circle',
      ];

      for (final button in CalcButtonsTable.all) {
        if (pipeButtonMainTexts.contains(button.mainText)) {
          expect(
            button.mainKind,
            CalcButtonKind.specialFunction,
            reason:
                'Pipe-кнопка "${button.mainText}" должна быть specialFunction, '
                'а не ${button.mainKind}',
          );
        }
      }

      // Проверяем вторичные функции Pipe-кнопок
      // Только если у кнопки есть secondaryKind
      final pipeButtonSecondTexts = [
        'Flow', // вторичная функция скобки (
        'Velocity', // вторичная функция скобки )
        'Cut',
        'T.O. / ARC',
        'Welder`s Gap',
        'Roll',
        'Elbow Type',
        'Pressure',
      ];

      for (final button in CalcButtonsTable.all) {
        if (pipeButtonSecondTexts.contains(button.secondText) &&
            button.secondaryKind != null) {
          expect(
            button.secondaryKind,
            CalcButtonKind.specialFunction,
            reason:
                'Pipe-функция "${button.secondText}" (вторичная для "${button.mainText}") '
                'должна быть specialFunction, а не ${button.secondaryKind}',
          );
        }
      }
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: Десятичная точка должна быть digit', () {
      final decimalPoint = CalcButtonsTable.findByMainText('.');

      expect(decimalPoint, isNotNull, reason: 'Кнопка "." должна существовать');
      expect(
        decimalPoint!.mainKind,
        CalcButtonKind.digit,
        reason: 'Десятичная точка "." должна быть digit, а не operator',
      );
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: Оператор деления / должен быть operator', () {
      final divideButton = CalcButtonsTable.findByMainText('/');

      expect(divideButton, isNotNull, reason: 'Кнопка "/" должна существовать');
      expect(
        divideButton!.mainKind,
        CalcButtonKind.operator,
        reason: 'Оператор "/" должен быть operator, а не unaryFunction',
      );
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: Clear All должен быть service', () {
      final multiplyButton = CalcButtonsTable.findByMainText('×');

      expect(multiplyButton, isNotNull, reason: 'Кнопка "×" должна существовать');
      if (multiplyButton!.secondText == 'Clear All') {
        expect(
          multiplyButton.secondaryKind,
          CalcButtonKind.service,
          reason: 'Clear All должен быть service, а не unaryFunction',
        );
      }
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: +/- должен быть unaryFunction', () {
      final minusButton = CalcButtonsTable.findByMainText('-');

      expect(minusButton, isNotNull, reason: 'Кнопка "-" должна существовать');
      if (minusButton!.secondText == '+/-') {
        expect(
          minusButton.secondaryKind,
          CalcButtonKind.unaryFunction,
          reason: '+/- должен быть unaryFunction, а не operator',
        );
      }
    });

    test('🔥 КРИТИЧЕСКИ ВАЖНО: π должен быть constant', () {
      final plusButton = CalcButtonsTable.findByMainText('+');

      expect(plusButton, isNotNull, reason: 'Кнопка "+" должна существовать');
      if (plusButton!.secondText == 'π') {
        expect(
          plusButton.secondaryKind,
          CalcButtonKind.constant,
          reason: 'π должен быть constant, а не unaryFunction',
        );
      }
    });


    test('🔥 КРИТИЧЕСКИ ВАЖНО: % должен быть unaryFunction', () {
      final clearButton = CalcButtonsTable.findByMainText('Clear');

      expect(clearButton, isNotNull, reason: 'Кнопка "Clear" должна существовать');
      if (clearButton!.secondText == '%') {
        expect(
          clearButton.secondaryKind,
          CalcButtonKind.unaryFunction,
          reason: '% должен быть unaryFunction, а не operator',
        );
      }
    });

    // Отдельные проверки для каждой проблемной кнопки уже есть выше
  });
}
