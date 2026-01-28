import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_fsm.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_state.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_event.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_action.dart';

/// Unit-тесты для ExpressionFSM
/// 
/// Тестируют изолированную логику FSM без зависимостей от ExpressionService или UI.
/// FSM определяет, что делать с expression при каждом событии.
void main() {
  late ExpressionFSM fsm;

  setUp(() {
    fsm = ExpressionFSM();
  });

  group('ExpressionFSM - Начальное состояние', () {
    test('FSM начинается в состоянии empty', () {
      expect(fsm.state, ExpressionState.empty);
    });
  });

  group('ExpressionFSM - Из состояния EMPTY', () {
    test('DigitEvent переводит в BUILDING и возвращает AppendDigit', () {
      final actions = fsm.onEvent(const DigitEvent('5'));

      expect(fsm.state, ExpressionState.building);
      expect(actions.length, 1);
      expect(actions[0], isA<AppendDigit>());
      expect((actions[0] as AppendDigit).digit, '5');
    });

    test('OperatorEvent с lastResult переводит в BUILDING и возвращает SetExpressionValue + AppendOperator', () {
      final actions = fsm.onEvent(
        const OperatorEvent('+'),
        lastResult: 10.0,
      );

      expect(fsm.state, ExpressionState.building);
      expect(actions.length, 2);
      expect(actions[0], isA<SetExpressionValue>());
      expect((actions[0] as SetExpressionValue).value, 10.0);
      expect(actions[1], isA<AppendOperator>());
      expect((actions[1] as AppendOperator).operator, '+');
    });

    test('OperatorEvent без lastResult возвращает NoOp', () {
      final actions = fsm.onEvent(const OperatorEvent('+'));

      expect(fsm.state, ExpressionState.empty);
      expect(actions.length, 1);
      expect(actions[0], isA<NoOp>());
    });

    test('Opening parenthesis ( без lastResult переводит в BUILDING и возвращает AppendOperator', () {
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Открывающая скобка разрешена из пустого состояния
      // Это начало нового выражения, не требующее предыдущего результата
      final actions = fsm.onEvent(const OperatorEvent('('));

      expect(fsm.state, ExpressionState.building);
      expect(actions.length, 1);
      expect(actions[0], isA<AppendOperator>());
      expect((actions[0] as AppendOperator).operator, '(');
    });

    test('ClearAllEvent возвращает ClearExpression', () {
      final actions = fsm.onEvent(const ClearAllEvent());

      expect(fsm.state, ExpressionState.empty);
      expect(actions.length, 1);
      expect(actions[0], isA<ClearExpression>());
    });
  });

  group('ExpressionFSM - Из состояния BUILDING', () {
    setUp(() {
      // Переводим FSM в состояние building
      fsm.onEvent(const DigitEvent('5'));
    });

    test('DigitEvent возвращает AppendDigit', () {
      final actions = fsm.onEvent(const DigitEvent('3'));

      expect(fsm.state, ExpressionState.building);
      expect(actions.length, 1);
      expect(actions[0], isA<AppendDigit>());
      expect((actions[0] as AppendDigit).digit, '3');
    });

    test('OperatorEvent возвращает AppendOperator', () {
      final actions = fsm.onEvent(const OperatorEvent('+'));

      expect(fsm.state, ExpressionState.building);
      expect(actions.length, 1);
      expect(actions[0], isA<AppendOperator>());
      expect((actions[0] as AppendOperator).operator, '+');
    });

    test('EqualsEvent переводит в AFTER_EQUALS и возвращает пустой список', () {
      final actions = fsm.onEvent(const EqualsEvent());

      expect(fsm.state, ExpressionState.afterEquals);
      expect(actions, isEmpty);
    });

    test('ClearEvent переводит в EMPTY и возвращает ClearExpression', () {
      final actions = fsm.onEvent(const ClearEvent());

      expect(fsm.state, ExpressionState.empty);
      expect(actions.length, 1);
      expect(actions[0], isA<ClearExpression>());
    });
  });

  group('ExpressionFSM - Из состояния AFTER_EQUALS', () {
    setUp(() {
      // Переводим FSM в состояние afterEquals
      fsm.onEvent(const DigitEvent('5'));
      fsm.onEvent(const OperatorEvent('+'));
      fsm.onEvent(const DigitEvent('5'));
      fsm.onEvent(const EqualsEvent());
    });

    test('DigitEvent переводит в BUILDING и возвращает ClearExpression + AppendDigit', () {
      final actions = fsm.onEvent(const DigitEvent('3'));

      expect(fsm.state, ExpressionState.building);
      expect(actions.length, 2);
      expect(actions[0], isA<ClearExpression>());
      expect(actions[1], isA<AppendDigit>());
      expect((actions[1] as AppendDigit).digit, '3');
    });

    test('OperatorEvent с lastResult переводит в BUILDING и возвращает ClearExpression + SetExpressionValue + AppendOperator', () {
      final actions = fsm.onEvent(
        const OperatorEvent('+'),
        lastResult: 10.0,
      );

      expect(fsm.state, ExpressionState.building);
      expect(actions.length, 3);
      expect(actions[0], isA<ClearExpression>());
      expect(actions[1], isA<SetExpressionValue>());
      expect((actions[1] as SetExpressionValue).value, 10.0);
      expect(actions[2], isA<AppendOperator>());
      expect((actions[2] as AppendOperator).operator, '+');
    });

    test('OperatorEvent без lastResult возвращает NoOp', () {
      final actions = fsm.onEvent(const OperatorEvent('+'));

      expect(fsm.state, ExpressionState.afterEquals);
      expect(actions.length, 1);
      expect(actions[0], isA<NoOp>());
    });

    test('EqualsEvent с lastResult возвращает NoOp (повторное вычисление)', () {
      final actions = fsm.onEvent(
        const EqualsEvent(),
        lastResult: 10.0,
      );

      expect(fsm.state, ExpressionState.afterEquals);
      expect(actions.length, 1);
      expect(actions[0], isA<NoOp>());
    });

    test('ClearEvent переводит в EMPTY и возвращает ClearExpression', () {
      final actions = fsm.onEvent(const ClearEvent());

      expect(fsm.state, ExpressionState.empty);
      expect(actions.length, 1);
      expect(actions[0], isA<ClearExpression>());
    });
  });

  group('ExpressionFSM - Из состояния ERROR', () {
    setUp(() {
      // Переводим FSM в состояние error
      fsm.onEvent(const ErrorEvent());
    });

    test('DigitEvent переводит в EMPTY и возвращает ClearExpression', () {
      final actions = fsm.onEvent(const DigitEvent('5'));

      expect(fsm.state, ExpressionState.empty);
      expect(actions.length, 1);
      expect(actions[0], isA<ClearExpression>());
    });

    test('ClearEvent переводит в EMPTY и возвращает ClearExpression', () {
      final actions = fsm.onEvent(const ClearEvent());

      expect(fsm.state, ExpressionState.empty);
      expect(actions.length, 1);
      expect(actions[0], isA<ClearExpression>());
    });

    test('OperatorEvent возвращает NoOp', () {
      final actions = fsm.onEvent(const OperatorEvent('+'));

      expect(fsm.state, ExpressionState.error);
      expect(actions.length, 1);
      expect(actions[0], isA<NoOp>());
    });
  });

  group('ExpressionFSM - Критические сценарии', () {
    test('После = ввод цифры очищает выражение (предотвращает баг 5+5+=)', () {
      // Симулируем: 5 + 5 =
      fsm.onEvent(const DigitEvent('5'));
      fsm.onEvent(const OperatorEvent('+'));
      fsm.onEvent(const DigitEvent('5'));
      fsm.onEvent(const EqualsEvent());

      // Вводим оператор - должно очистить и установить результат
      final actions = fsm.onEvent(
        const OperatorEvent('+'),
        lastResult: 10.0,
      );

      // ❗ КРИТИЧЕСКИ ВАЖНО: Должно быть ClearExpression первым действием
      expect(actions[0], isA<ClearExpression>());
      expect(actions.length, 3);
    });

    test('После = ввод цифры очищает выражение', () {
      // Симулируем: 5 + 5 =
      fsm.onEvent(const DigitEvent('5'));
      fsm.onEvent(const OperatorEvent('+'));
      fsm.onEvent(const DigitEvent('5'));
      fsm.onEvent(const EqualsEvent());

      // Вводим цифру - должно очистить и начать новое выражение
      final actions = fsm.onEvent(const DigitEvent('3'));

      // ❗ КРИТИЧЕСКИ ВАЖНО: Должно быть ClearExpression первым действием
      expect(actions[0], isA<ClearExpression>());
      expect(actions.length, 2);
    });
  });

  group('ExpressionFSM - reset', () {
    test('reset переводит FSM в состояние empty', () {
      // Переводим FSM в другое состояние
      fsm.onEvent(const DigitEvent('5'));
      expect(fsm.state, ExpressionState.building);

      // Сбрасываем
      fsm.reset();
      expect(fsm.state, ExpressionState.empty);
    });
  });
}
