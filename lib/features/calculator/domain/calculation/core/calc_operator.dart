/// {@template calc_operator.class}
/// Бинарные операторы калькулятора.
/// {@endtemplate}
enum CalcOperator {
  /// Сложение
  add,

  /// Вычитание
  subtract,

  /// Умножение
  multiply,

  /// Деление
  divide,
}

/// {@template calc_operator_precedence.class}
/// Приоритет операторов для Shunting Yard алгоритма.
///
/// Возвращает приоритет оператора (чем больше, тем выше приоритет).
/// {@endtemplate}
int precedence(CalcOperator op) {
  switch (op) {
    case CalcOperator.add:
    case CalcOperator.subtract:
      return 1;
    case CalcOperator.multiply:
    case CalcOperator.divide:
      return 2;
  }
}

/// {@template calc_operator_symbol.class}
/// Символ оператора для отображения.
/// {@endtemplate}
String operatorSymbol(CalcOperator op) {
  switch (op) {
    case CalcOperator.add:
      return '+';
    case CalcOperator.subtract:
      return '-';
    case CalcOperator.multiply:
      return '×';
    case CalcOperator.divide:
      return '÷';
  }
}

