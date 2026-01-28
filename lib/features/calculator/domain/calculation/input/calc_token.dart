import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';

/// {@template calc_token.class}
/// Базовый класс для токенов выражения калькулятора.
///
/// Используется вместо парсинга строки для безопасного вычисления.
/// {@endtemplate}
sealed class CalcToken {}

/// {@template number_token.class}
/// Токен числа.
/// {@endtemplate}
class NumberToken extends CalcToken {
  /// Значение числа
  final double value;

  /// {@macro number_token.class}
  NumberToken(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NumberToken && runtimeType == other.runtimeType && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'NumberToken($value)';
}

/// {@template operator_token.class}
/// Токен бинарного оператора.
/// {@endtemplate}
class OperatorToken extends CalcToken {
  /// Оператор
  final CalcOperator op;

  /// {@macro operator_token.class}
  OperatorToken(this.op);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OperatorToken &&
          runtimeType == other.runtimeType &&
          op == other.op;

  @override
  int get hashCode => op.hashCode;

  @override
  String toString() => 'OperatorToken($op)';
}

/// {@template left_paren_token.class}
/// Токен открывающей скобки.
///
/// Используется для изменения порядка операций.
/// Не попадает в RPN, только управляет структурой выражения.
/// {@endtemplate}
class LeftParenToken extends CalcToken {
  /// {@macro left_paren_token.class}
  LeftParenToken();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeftParenToken && runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'LeftParenToken()';
}

/// {@template right_paren_token.class}
/// Токен закрывающей скобки.
///
/// Используется для изменения порядка операций.
/// Не попадает в RPN, только управляет структурой выражения.
/// {@endtemplate}
class RightParenToken extends CalcToken {
  /// {@macro right_paren_token.class}
  RightParenToken();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RightParenToken && runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'RightParenToken()';
}

