import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/input_mode_router.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/input_mode_type.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/fraction_input_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/expression_input_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/measurement_input_buffer.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_fsm.dart';

// ===== TEST DOUBLES (FAKES) =====

/// Fake для MeasurementInputBuffer с отслеживанием вызовов
class TestableMeasurementInput extends MeasurementInputBuffer {
  int digitCallCount = 0;
  int slashCallCount = 0;
  int resetCallCount = 0;
  int finalizeCallCount = 0;
  double? finalizeReturnValue;

  @override
  void onDigit(String d) {
    digitCallCount++;
    super.onDigit(d);
  }

  @override
  void onSlash() {
    slashCallCount++;
    super.onSlash();
  }

  @override
  void reset() {
    resetCallCount++;
    super.reset();
  }

  @override
  double finalize() {
    finalizeCallCount++;
    if (finalizeReturnValue != null) {
      // Устанавливаем значение для возврата
      // Для этого нужно установить состояние буфера
      if (state == MeasurementState.idle) {
        // Если буфер пуст, устанавливаем значение через onDigit
        onDigit(finalizeReturnValue!.toString().replaceAll('.', ''));
      }
    }
    final result = super.finalize();
    return finalizeReturnValue ?? result;
  }
}

/// Fake для ICalculatorExpressionService
class TestableExpressionService implements ICalculatorExpressionService {
  String _expression = '';
  int addCharacterCount = 0;
  int clearExpressionCount = 0;
  int calculateCount = 0;
  String? lastAddedCharacter;

  @override
  String get currentExpression => _expression;

  @override
  void addCharacter(String character) {
    addCharacterCount++;
    lastAddedCharacter = character;
    _expression += character;
  }

  @override
  void clearExpression() {
    clearExpressionCount++;
    _expression = '';
  }

  @override
  void deleteLastCharacter() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
    }
  }

  @override
  Future<String> calculate(String expression) async {
    calculateCount++;
    // Простая заглушка для тестов
    return '10';
  }

  @override
  bool isMathOperator(String character) {
    return ['+', '-', '*', '/', '×', '÷'].contains(character);
  }

  @override
  bool isDigit(String character) {
    return RegExp(r'\d').hasMatch(character);
  }

  @override
  String get currentResult => '0';

  @override
  void addFunction(String function) {}

  @override
  void addConstant(String constant) {}

  @override
  void setExpression(String expression) {
    _expression = expression;
  }

  @override
  String processFunctions(String expression) => expression;

  @override
  String processPower(String expression) => expression;

  @override
  double evaluateWithParentheses(String expression) => 0.0;

  @override
  double evaluateSimple(String expression) => 0.0;
}

// ===== TESTS =====

void main() {
  group('InputModeRouter', () {
    late ValueNotifier<InputModeType> mode;
    late ValueNotifier<String> display;
    late ValueNotifier<String> expressionValue;
    late TestableMeasurementInput buffer;
    late FractionInputController fraction;
    late ExpressionInputController expression;
    late TestableExpressionService expressionService;

    setUp(() {
      mode = ValueNotifier(InputModeType.expression);
      display = ValueNotifier('0');
      expressionValue = ValueNotifier('');
      buffer = TestableMeasurementInput();
      expressionService = TestableExpressionService();
      fraction = FractionInputController(buffer: buffer, display: display);
      final fsm = ExpressionFSM();
      expression = ExpressionInputController(
        fsm: fsm,
        expression: expressionService,
        display: display,
        expressionValue: expressionValue,
      );
    });

    // ===== 1. Стартовый режим =====

    test('InputModeRouter starts in expression mode', () {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      expect(mode.value, InputModeType.expression);
      expect(router.isFractionMode, false);
    });

    // ===== 2. `/` активирует дробь (ЕДИНСТВЕННЫЙ триггер) =====

    test('Slash activates fraction mode when expression is empty', () {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      router.onSlash(currentExpression: '');

      expect(mode.value, InputModeType.fraction);
      expect(buffer.slashCallCount, 1);
      expect(router.isFractionMode, true);
    });

    test('Slash activates fraction mode when expression is "0"', () {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      router.onSlash(currentExpression: '0');

      expect(mode.value, InputModeType.fraction);
      expect(buffer.slashCallCount, 1);
    });

    // ===== 3. `÷` НЕ активирует дробь (ключевой тест) =====

    test('Division operator (÷) never activates fraction mode', () async {
      // Устанавливаем FSM в состояние building, чтобы оператор обрабатывался
      await expression.onDigit('5');
      
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      await router.onOperator('÷');

      expect(mode.value, InputModeType.expression);
      expect(buffer.slashCallCount, 0);
      expect(expressionService.addCharacterCount, greaterThan(0));
      expect(expressionService.lastAddedCharacter, '/'); // Нормализуется в '/'
    });

    test('Other operators never activate fraction mode', () async {
      // Устанавливаем FSM в состояние building, чтобы операторы обрабатывались
      await expression.onDigit('5');
      
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      final initialCount = expressionService.addCharacterCount;
      await router.onOperator('+');
      await router.onOperator('-');
      await router.onOperator('×');

      expect(mode.value, InputModeType.expression);
      expect(buffer.slashCallCount, 0);
      expect(expressionService.addCharacterCount - initialCount, 3);
    });

    // ===== 4. `/` с числом в expression → оператор деления =====

    test('Slash with number in expression is division operator, not fraction', () async {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Сначала вводим число
      await router.onDigit('2');
      await router.onDigit('0');

      // Теперь `/` должен быть оператором деления
      router.onSlash(currentExpression: expressionService.currentExpression);

      expect(mode.value, InputModeType.expression);
      expect(buffer.slashCallCount, 0);
      expect(expressionService.addCharacterCount, 3); // '2', '0', '/'
      expect(expressionService.lastAddedCharacter, '/');
    });

    // ===== 5. Цифры идут в нужный контроллер =====

    test('Digit goes to expression in expression mode', () async {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      await router.onDigit('7');

      expect(expressionService.addCharacterCount, 1);
      expect(buffer.digitCallCount, 0);
    });

    test('Digit goes to fraction in fraction mode', () {
      mode.value = InputModeType.fraction;

      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      router.onDigit('7'); // fraction.onDigit не async

      expect(buffer.digitCallCount, 1);
      expect(expressionService.addCharacterCount, 0);
    });

    // ===== 6. Finalize дроби по `=` =====

    test('Equals finalizes fraction and switches to expression', () async {
      mode.value = InputModeType.fraction;
      buffer.finalizeReturnValue = 0.125;
      // Устанавливаем состояние буфера для финализации
      buffer.onDigit('1');
      buffer.onSlash();
      buffer.onDigit('8');

      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      await router.onEquals();

      expect(buffer.finalizeCallCount, 1);
      expect(mode.value, InputModeType.expression);
      // Проверяем, что значение было установлено в expression
      expect(expressionValue.value.contains('0.125') || 
             expressionService.currentExpression.contains('0.125'), true);
    });

    // ===== 7. `=` в expression mode не трогает дробь =====

    test('Equals in expression mode does not touch fraction', () async {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      await router.onEquals();

      expect(buffer.finalizeCallCount, 0);
      // FSM теперь всегда используется через expression.onEquals()
    });

    test('Equals in expression mode calls expression.onEquals if no callback', () async {
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Нужно вызвать onDigit(), чтобы FSM перешёл в состояние building
      // Простое добавление символов в expressionService не переводит FSM в building
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Вводим цифры через router, чтобы FSM правильно инициализировался
      await router.onDigit('1');
      await router.onDigit('0');

      // Теперь FSM в состоянии building, можно вычислять
      await router.onEquals();

      expect(expressionService.calculateCount, 1);
      expect(buffer.finalizeCallCount, 0);
    });

    // ===== 8. Reset дроби возвращает режим =====

    test('resetFraction clears fraction mode', () {
      mode.value = InputModeType.fraction;

      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      router.resetFraction();

      expect(mode.value, InputModeType.expression);
      expect(buffer.resetCallCount, 1);
      expect(router.isFractionMode, false);
    });

    // ===== 9. Интеграционный сценарий: `20 ÷ 2` НЕ превращается в дробь =====

    test('20 ÷ 2 never activates fraction mode', () async {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Вводим "20"
      router.onDigit('2');
      router.onDigit('0');

      // Нажимаем "÷"
      router.onOperator('÷');

      // Вводим "2"
      router.onDigit('2');

      // Проверяем, что режим остался expression
      expect(mode.value, InputModeType.expression);
      expect(buffer.digitCallCount, 0);
      expect(buffer.slashCallCount, 0);
      expect(expressionService.addCharacterCount, 4); // '2', '0', '/', '2'
      expect(expressionService.lastAddedCharacter, '2');
      // Проверяем, что оператор был нормализован в '/'
      expect(expressionService.currentExpression.contains('/'), true);
    });

    // ===== 10. Интеграционный сценарий: `1 / 8` активирует дробь =====

    test('1 / 8 activates fraction mode', () async {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Начинаем с пустого expression и активируем дробь
      router.onSlash(currentExpression: ''); // Передаём пустое выражение

      // Проверяем, что режим переключился в fraction
      expect(mode.value, InputModeType.fraction);
      expect(buffer.slashCallCount, 1);

      // Вводим "1" в режиме дроби
      router.onDigit('1');
      // Вводим "8" в режиме дроби
      router.onDigit('8');

      expect(buffer.digitCallCount, 2);
      expect(expressionService.addCharacterCount, 0); // Ничего не попало в expression
    });

    // ===== 11. Интеграционный сценарий: `/` с числом → деление =====

    test('Slash after number is division, not fraction', () {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Вводим "20"
      router.onDigit('2');
      router.onDigit('0');

      // Нажимаем "/" с числом в expression
      router.onSlash(currentExpression: '20');

      expect(mode.value, InputModeType.expression);
      expect(buffer.slashCallCount, 0);
      expect(expressionService.addCharacterCount, 3); // '2', '0', '/'
      expect(expressionService.lastAddedCharacter, '/');
    });

    // ===== 12. Переключение режимов =====

    test('Mode switches correctly between expression and fraction', () {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Начинаем в expression
      expect(mode.value, InputModeType.expression);

      // Активируем дробь
      router.onSlash(currentExpression: '');
      expect(mode.value, InputModeType.fraction);

      // Сбрасываем дробь
      router.resetFraction();
      expect(mode.value, InputModeType.expression);
    });

    // ===== 13. Множественные цифры в разных режимах =====

    test('Multiple digits route correctly in expression mode', () {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      router.onDigit('1');
      router.onDigit('2');
      router.onDigit('3');

      expect(expressionService.addCharacterCount, 3);
      expect(buffer.digitCallCount, 0);
    });

    test('Multiple digits route correctly in fraction mode', () {
      mode.value = InputModeType.fraction;

      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      router.onDigit('1');
      router.onDigit('2');
      router.onDigit('3');

      expect(buffer.digitCallCount, 3);
      expect(expressionService.addCharacterCount, 0);
    });

    // ===== 14. Проверка isFractionMode =====

    test('isFractionMode returns correct value', () {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      expect(router.isFractionMode, false);

      mode.value = InputModeType.fraction;
      expect(router.isFractionMode, true);

      mode.value = InputModeType.expression;
      expect(router.isFractionMode, false);
    });

    // ===== 15. 🔥 КРИТИЧЕСКИЙ ТЕСТ: Цифры после открывающей скобки =====

    test('Digits allowed after opening parenthesis', () async {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Вводим открывающую скобку
      await router.onOperator('(');

      // 🔥 КРИТИЧЕСКИ ВАЖНО: После оператора режим ДОЛЖЕН быть expression
      expect(mode.value, InputModeType.expression);

      // Вводим цифру после скобки
      await router.onDigit('2');

      // Проверяем, что цифра попала в expression, а не в fraction
      expect(expressionService.addCharacterCount, 2); // '(' и '2'
      expect(buffer.digitCallCount, 0); // Не должно попасть в fraction
      expect(expressionService.currentExpression, '(2');

      // Продолжаем ввод: оператор, цифра, закрывающая скобка
      await router.onOperator('+');
      await router.onDigit('3');
      await router.onOperator(')');

      // Проверяем, что всё выражение корректно сформировано
      expect(expressionService.currentExpression, '(2+3)');
      expect(mode.value, InputModeType.expression);
    });

    test('Full expression with parentheses: (2+3)×4', () async {
      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Вводим полное выражение: (2+3)×4
      await router.onOperator('(');
      await router.onDigit('2');
      await router.onOperator('+');
      await router.onDigit('3');
      await router.onOperator(')');
      await router.onOperator('×');
      await router.onDigit('4');

      // Проверяем, что выражение корректно сформировано
      expect(expressionService.currentExpression, '(2+3)×4');
      expect(mode.value, InputModeType.expression);
      expect(buffer.digitCallCount, 0); // Ни одна цифра не попала в fraction
    });

    test('Operator after parenthesis resets fraction mode', () async {
      // Начинаем в режиме fraction
      mode.value = InputModeType.fraction;
      buffer.onDigit('1');
      buffer.onSlash();
      buffer.onDigit('8');

      final router = InputModeRouter(
        mode: mode,
        fraction: fraction,
        expression: expression,
      );

      // Запоминаем начальное количество вызовов
      final initialDigitCallCount = buffer.digitCallCount; // Должно быть 2 ('1' и '8')

      // Вводим оператор (скобку) - это должно сбросить fraction режим
      await router.onOperator('(');

      // Проверяем, что режим переключился в expression
      expect(mode.value, InputModeType.expression);
      expect(buffer.resetCallCount, greaterThanOrEqualTo(1)); // Fraction buffer должен быть сброшен

      // Вводим цифру - она должна попасть в expression, а НЕ в fraction
      await router.onDigit('2');
      expect(expressionService.addCharacterCount, 2); // '(' и '2'
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Цифра НЕ должна попасть в fraction после оператора
      expect(buffer.digitCallCount, initialDigitCallCount); // Не должно увеличиться
    });
  });
}
