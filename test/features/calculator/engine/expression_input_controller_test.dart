import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/expression_input_controller.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_fsm.dart';
import 'package:flutter/foundation.dart';

/// Unit-тесты для ExpressionInputController
/// 
/// Тестируют правильный lifecycle expression после `=`
/// и предотвращение бага "5+5+=" вместо "10+"
void main() {
  late ExpressionInputController controller;
  late ICalculatorExpressionService expressionService;
  late ExpressionFSM fsm;
  late ValueNotifier<String> display;
  late ValueNotifier<String> expressionValue;

  setUp(() {
    expressionService = CalculatorExpressionService();
    fsm = ExpressionFSM();
    display = ValueNotifier<String>('0');
    expressionValue = ValueNotifier<String>('');
    controller = ExpressionInputController(
      fsm: fsm,
      expression: expressionService,
      display: display,
      expressionValue: expressionValue,
    );
  });

  group('ExpressionInputController - Lifecycle после =', () {
    test('После = ввод цифры начинает новое выражение', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Проверяем, что результат установлен
      expect(display.value, '10');
      expect(expressionValue.value, '10');

      // Вводим цифру 3 - должно начаться новое выражение
      controller.onDigit('3');

      // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ должно быть "103" или "10 3"
      expect(expressionValue.value, '3');
      expect(display.value, '3');
    });

    test('После = оператор продолжает от result', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Проверяем, что результат установлен
      expect(display.value, '10');
      expect(expressionValue.value, '10');

      // Вводим оператор + - должно стать "10+" или "10.0+"
      controller.onOperator('+');

      // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ должно быть "5+5+"
      expect(expressionValue.value, anyOf(['10+', '10.0+']));
      expect(display.value, anyOf(['10+', '10.0+']));
    });

    test('Старое выражение не протекает после =', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Проверяем, что старое выражение удалено
      expect(expressionService.currentExpression, '10');
      
      // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ должно содержать старое выражение
      expect(expressionService.currentExpression, isNot(contains('5+5')));
      expect(expressionService.currentExpression, isNot(contains('+')));
    });

    test('После = оператор + цифра работает корректно', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Вводим оператор +
      controller.onOperator('+');
      expect(expressionValue.value, anyOf(['10+', '10.0+']));

      // Вводим цифру 3
      controller.onDigit('3');
      
      // ❗ КРИТИЧЕСКИ ВАЖНО: Должно быть "10+3" или "10.0+3", НЕ "5+5+3"
      expect(expressionValue.value, anyOf(['10+3', '10.0+3']));
      expect(display.value, anyOf(['10+3', '10.0+3']));
    });

    test('Множественные вычисления работают корректно', () async {
      // Первое вычисление: 5 + 5 = 10
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();
      expect(display.value, '10');

      // Продолжаем: 10 + 3 = 13
      controller.onOperator('+');
      controller.onDigit('3');
      await controller.onEquals();
      
      // ❗ КРИТИЧЕСКИ ВАЖНО: Должно быть 13, НЕ ошибка
      expect(display.value, '13');
      expect(expressionValue.value, '13');
    });

    test('Ввод цифры после = сбрасывает флаг _afterEquals', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Вводим цифру - флаг должен сброситься
      controller.onDigit('3');
      
      // Вводим ещё цифру - должно продолжаться новое выражение
      controller.onDigit('4');
      expect(expressionValue.value, '34');
    });

    test('Ввод оператора после = сбрасывает флаг _afterEquals', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Вводим оператор - флаг должен сброситься
      controller.onOperator('+');
      
      // Вводим цифру - должно продолжаться выражение
      controller.onDigit('3');
      expect(expressionValue.value, anyOf(['10+3', '10.0+3']));
    });
  });

  group('ExpressionInputController - Очистка', () {
    test('clearEntry сбрасывает флаг _afterEquals', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Очищаем
      controller.clearEntry();

      // Проверяем, что всё сброшено
      expect(display.value, '0');
      expect(expressionValue.value, '');
      expect(expressionService.currentExpression, '');
    });

    test('clearAll сбрасывает флаг _afterEquals', () async {
      // Вводим: 5 + 5 =
      controller.onDigit('5');
      controller.onOperator('+');
      controller.onDigit('5');
      await controller.onEquals();

      // Полная очистка
      controller.clearAll();

      // Проверяем, что всё сброшено
      expect(display.value, '0');
      expect(expressionValue.value, '');
      expect(expressionService.currentExpression, '');
    });
  });

  group('ExpressionInputController - setValue', () {
    test('setValue сбрасывает флаг _afterEquals', () {
      // Устанавливаем значение (например, после дроби)
      controller.setValue(0.125);

      // Проверяем, что значение установлено
      expect(display.value, '0.125');
      expect(expressionValue.value, '0.125');

      // Вводим оператор - должно работать нормально
      controller.onOperator('+');
      expect(expressionValue.value, '0.125+');
    });
  });

  group('ExpressionInputController - Форматирование целых чисел', () {
    test('Целое число не превращается в 3.0 после оператора', () async {
      // Вводим: 3
      controller.onDigit('3');
      expect(expressionValue.value, '3');

      // Вводим оператор ÷
      controller.onOperator('÷');
      
      // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ должно быть "3.0/"
      expect(expressionValue.value, '3/');
      expect(expressionValue.value, isNot(contains('3.0')));
    });

    test('Целое число не превращается в 4.0 после оператора', () async {
      // Вводим: 4
      controller.onDigit('4');
      expect(expressionValue.value, '4');

      // Вводим оператор -
      controller.onOperator('-');
      
      // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ должно быть "4.0-"
      expect(expressionValue.value, '4-');
      expect(expressionValue.value, isNot(contains('4.0')));
    });

    test('Результат вычисления целого числа форматируется без .0', () async {
      // Вводим: 2 + 2 =
      controller.onDigit('2');
      controller.onOperator('+');
      controller.onDigit('2');
      await controller.onEquals();

      // ❗ КРИТИЧЕСКИ ВАЖНО: Должно быть "4", НЕ "4.0"
      expect(display.value, '4');
      expect(display.value, isNot(contains('4.0')));
      expect(expressionValue.value, '4');
    });
  });

  group('ExpressionInputController - Вычисление при первом =', () {
    test('Результат вычисляется при первом нажатии =', () async {
      // Вводим: 2 + 2
      controller.onDigit('2');
      controller.onOperator('+');
      controller.onDigit('2');
      
      // Проверяем, что выражение есть
      expect(expressionValue.value, '2+2');

      // Нажимаем = первый раз
      await controller.onEquals();

      // ❗ КРИТИЧЕСКИ ВАЖНО: Результат должен появиться сразу
      expect(display.value, '4');
      expect(expressionValue.value, '4');
    });

    test('Второе нажатие = не пересчитывает', () async {
      // Вводим: 2 + 2 =
      controller.onDigit('2');
      controller.onOperator('+');
      controller.onDigit('2');
      await controller.onEquals();
      
      expect(display.value, '4');

      // Нажимаем = второй раз
      await controller.onEquals();

      // ❗ КРИТИЧЕСКИ ВАЖНО: Результат остаётся тем же
      expect(display.value, '4');
      expect(expressionValue.value, '4');
    });

    test('Вычисление работает для разных операций', () async {
      // Тест 1: 4 - 1 =
      controller.onDigit('4');
      controller.onOperator('-');
      controller.onDigit('1');
      await controller.onEquals();
      expect(display.value, '3');

      // Тест 2: 3 ÷ 2 =
      controller.onDigit('3');
      controller.onOperator('÷');
      controller.onDigit('2');
      await controller.onEquals();
      expect(display.value, anyOf(['1.5', '1,5'])); // Может быть с запятой или точкой

      // Тест 3: 1.5 × 5 =
      controller.onDigit('1');
      controller.onDigit('.');
      controller.onDigit('5');
      controller.onOperator('×');
      controller.onDigit('5');
      await controller.onEquals();
      expect(display.value, anyOf(['7.5', '7,5']));
    });
  });
}
