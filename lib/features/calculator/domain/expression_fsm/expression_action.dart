/// {@template expression_action.class}
/// Действия, которые FSM возвращает для выполнения.
///
/// FSM не мутирует expression напрямую, а возвращает инструкции.
/// Это упрощает тестирование и делает поведение детерминированным.
/// {@endtemplate}
sealed class ExpressionAction {
  const ExpressionAction();
}

/// Очистить выражение
class ClearExpression extends ExpressionAction {
  const ClearExpression();
}

/// Добавить цифру к выражению
class AppendDigit extends ExpressionAction {
  final String digit;
  const AppendDigit(this.digit);
}

/// Добавить оператор к выражению
class AppendOperator extends ExpressionAction {
  final String operator;
  const AppendOperator(this.operator);
}

/// Установить значение выражения (например, после вычисления)
class SetExpressionValue extends ExpressionAction {
  final double value;
  const SetExpressionValue(this.value);
}

/// Ничего не делать
class NoOp extends ExpressionAction {
  const NoOp();
}
