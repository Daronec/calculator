import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/calc_token.dart';

/// {@template expression_evaluator.class}
/// Вычислитель выражений на основе токенов.
///
/// Использует алгоритм Shunting Yard для преобразования в RPN,
/// затем вычисляет результат.
///
/// **ЗОЛОТОЕ ПРАВИЛО:** Никогда не парсит строку, работает только с токенами.
/// {@endtemplate}
class ExpressionEvaluator {
  /// Преобразует список токенов в обратную польскую нотацию (RPN).
  ///
  /// Использует алгоритм Shunting Yard с поддержкой скобок.
  /// Скобки не попадают в RPN, они только управляют порядком операций.
  static List<CalcToken> toRpn(List<CalcToken> tokens) {
    final output = <CalcToken>[];
    final stack = <CalcToken>[];

    for (final token in tokens) {
      if (token is NumberToken) {
        output.add(token);
      } else if (token is OperatorToken) {
        // Пока в стеке есть операторы с большим или равным приоритетом,
        // переносим их в выход
        while (stack.isNotEmpty &&
            stack.last is OperatorToken &&
            precedence((stack.last as OperatorToken).op) >=
                precedence(token.op)) {
          output.add(stack.removeLast());
        }
        stack.add(token);
      } else if (token is LeftParenToken) {
        // Открывающая скобка всегда в стек
        stack.add(token);
      } else if (token is RightParenToken) {
        // Переносим все операторы до открывающей скобки в выход
        while (stack.isNotEmpty && stack.last is! LeftParenToken) {
          output.add(stack.removeLast());
        }

        // Проверяем, что нашли открывающую скобку
        if (stack.isEmpty) {
          throw StateError('Несоответствие скобок: лишняя закрывающая скобка');
        }

        // Удаляем открывающую скобку (она не попадает в RPN)
        stack.removeLast();
      }
    }

    // Переносим оставшиеся операторы из стека в выход
    while (stack.isNotEmpty) {
      final token = stack.removeLast();
      if (token is LeftParenToken) {
        throw StateError('Несоответствие скобок: незакрытая открывающая скобка');
      }
      output.add(token);
    }

    return output;
  }

  /// Вычисляет выражение в обратной польской нотации (RPN).
  ///
  /// Выбрасывает [StateError], если выражение невалидно.
  static double evalRpn(List<CalcToken> rpn) {
    final stack = <double>[];

    for (final token in rpn) {
      if (token is NumberToken) {
        stack.add(token.value);
      } else if (token is OperatorToken) {
        if (stack.length < 2) {
          throw StateError('Недостаточно операндов для оператора ${token.op}');
        }

        final b = stack.removeLast();
        final a = stack.removeLast();

        switch (token.op) {
          case CalcOperator.add:
            stack.add(a + b);
            break;
          case CalcOperator.subtract:
            stack.add(a - b);
            break;
          case CalcOperator.multiply:
            stack.add(a * b);
            break;
          case CalcOperator.divide:
            if (b == 0) {
              throw StateError('Деление на ноль');
            }
            stack.add(a / b);
            break;
        }
      }
    }

    if (stack.length != 1) {
      throw StateError('Невалидное выражение: ожидался один результат, получено ${stack.length}');
    }

    return stack.single;
  }

  /// Вычисляет выражение из списка токенов.
  ///
  /// Выбрасывает [StateError], если выражение невалидно.
  static double evaluate(List<CalcToken> tokens) {
    if (tokens.isEmpty) {
      return 0.0;
    }

    // Если выражение заканчивается оператором — отбрасываем его
    final cleanTokens = tokens.last is OperatorToken
        ? tokens.sublist(0, tokens.length - 1)
        : tokens;

    if (cleanTokens.isEmpty) {
      return 0.0;
    }

    final rpn = toRpn(cleanTokens);
    return evalRpn(rpn);
  }
}

