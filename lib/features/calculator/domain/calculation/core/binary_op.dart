/// {@template binary_op.enum}
/// Бинарные операторы для выражений.
///
/// Используется в AST для представления операций.
/// {@endtemplate}
enum BinaryOp {
  /// Сложение
  add,

  /// Вычитание
  sub,

  /// Умножение
  mul,

  /// Деление
  div,
}

/// {@template binary_op_eval.extension}
/// Расширение для вычисления бинарных операций.
/// {@endtemplate}
extension BinaryOpEval on BinaryOp {
  /// Применить операцию к двум числам
  /// 
  /// Выбрасывает исключение при делении на ноль.
  double apply(double a, double b) {
    switch (this) {
      case BinaryOp.add:
        return a + b;
      case BinaryOp.sub:
        return a - b;
      case BinaryOp.mul:
        return a * b;
      case BinaryOp.div:
        if (b == 0) {
          throw Exception('Division by zero');
        }
        return a / b;
    }
  }
}
