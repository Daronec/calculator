import 'package:calc/features/calculator/domain/calculation/core/binary_op.dart';

/// {@template expr_token.class}
/// Токен для построения AST.
///
/// Используется в ExpressionBuilder для промежуточного представления.
/// {@endtemplate}
sealed class ExprToken {}

/// {@template number_token.class}
/// Токен числа.
/// {@endtemplate}
class NumberToken extends ExprToken {
  /// Значение числа
  final double value;

  NumberToken(this.value);

  @override
  String toString() => value.toString();
}

/// {@template operator_token.class}
/// Токен оператора.
/// {@endtemplate}
class OperatorToken extends ExprToken {
  /// Операция
  final BinaryOp op;

  OperatorToken(this.op);

  @override
  String toString() {
    return switch (op) {
      BinaryOp.add => '+',
      BinaryOp.sub => '-',
      BinaryOp.mul => '×',
      BinaryOp.div => '÷',
    };
  }
}
