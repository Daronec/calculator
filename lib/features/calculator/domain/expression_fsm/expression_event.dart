/// {@template expression_event.class}
/// События, которые обрабатывает FSM жизненного цикла выражения.
///
/// FSM реагирует на семантические события, а не на кнопки напрямую.
/// {@endtemplate}
sealed class ExpressionEvent {
  const ExpressionEvent();
}

/// Событие ввода цифры
class DigitEvent extends ExpressionEvent {
  final String digit;
  const DigitEvent(this.digit);
}

/// Событие ввода оператора
class OperatorEvent extends ExpressionEvent {
  final String operator;
  const OperatorEvent(this.operator);
}

/// Событие нажатия `=`
class EqualsEvent extends ExpressionEvent {
  const EqualsEvent();
}

/// Событие очистки текущего ввода (C)
class ClearEvent extends ExpressionEvent {
  const ClearEvent();
}

/// Событие полной очистки (AC)
class ClearAllEvent extends ExpressionEvent {
  const ClearAllEvent();
}

/// Событие ошибки вычисления
class ErrorEvent extends ExpressionEvent {
  const ErrorEvent();
}
