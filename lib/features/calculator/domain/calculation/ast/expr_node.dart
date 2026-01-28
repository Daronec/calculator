import 'package:calc/features/calculator/domain/calculation/core/binary_op.dart';

/// {@template expr_node.class}
/// Узел AST (Abstract Syntax Tree) для выражений.
///
/// Expression ≠ String.
/// AST хранит только числа и операторы.
/// Дробь → число ДО AST.
/// Unit / Conv → вне AST.
/// calculate() = eval(AST).
/// {@endtemplate}
sealed class ExprNode {
  /// Вычислить значение узла
  double eval();
}

/// {@template number_node.class}
/// Узел AST для числа.
/// {@endtemplate}
class NumberNode extends ExprNode {
  /// Значение числа
  final double value;

  NumberNode(this.value);

  @override
  double eval() => value;

  @override
  String toString() => value.toString();
}

/// {@template binary_node.class}
/// Узел AST для бинарной операции.
/// {@endtemplate}
class BinaryNode extends ExprNode {
  /// Левый операнд
  final ExprNode left;

  /// Правый операнд
  final ExprNode right;

  /// Операция
  final BinaryOp op;

  BinaryNode(this.left, this.right, this.op);

  @override
  double eval() {
    final l = left.eval();
    final r = right.eval();
    return op.apply(l, r);
  }

  @override
  String toString() {
    final opSymbol = switch (op) {
      BinaryOp.add => '+',
      BinaryOp.sub => '-',
      BinaryOp.mul => '×',
      BinaryOp.div => '÷',
    };
    return '($left $opSymbol $right)';
  }
}
