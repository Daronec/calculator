import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/calc_token.dart';
import 'package:calc/features/calculator/domain/calculation/input/display_mode.dart';
import 'package:calc/features/calculator/domain/calculation/formatting/number_formatter.dart';
import 'package:calc/core/units/unit.dart';

/// {@template token_formatter.class}
/// Форматирование токенов для отображения.
///
/// Преобразует токены в строку для UI и Paperless Tape.
/// Поддерживает различные режимы отображения чисел и единицы измерения.
/// {@endtemplate}
class TokenFormatter {
  /// Форматирует число для отображения.
  ///
  /// Использует режим отображения по умолчанию (десятичный).
  /// Если указана [displayUnit], форматирует с учётом единицы измерения.
  static String formatNumber(double baseValue, {Unit? displayUnit}) {
    if (displayUnit != null) {
      // Конвертируем из базовых единиц в display unit
      final valueInDisplay = displayUnit.convertFromBase(baseValue);
      return '${valueInDisplay.toStringAsFixed(4)} ${displayUnit.symbol}';
    }
    return NumberFormatter.format(baseValue, DisplayMode.decimal);
  }

  /// Форматирует число с указанным режимом отображения.
  static String formatNumberWithMode(double value, DisplayMode mode) {
    return NumberFormatter.format(value, mode);
  }

  /// Преобразует список токенов в строку для отображения.
  static String tokensToString(List<CalcToken> tokens) {
    return tokens.map((t) {
      if (t is NumberToken) {
        return formatNumber(t.value);
      }
      if (t is OperatorToken) {
        return operatorSymbol(t.op);
      }
      if (t is LeftParenToken) {
        return '(';
      }
      if (t is RightParenToken) {
        return ')';
      }
      return '';
    }).join(' ');
  }

  /// Преобразует список токенов в строку для Paperless Tape.
  ///
  /// Формат: "18 ÷ 6 = 3"
  static String formatForTape(List<CalcToken> tokens, double result) {
    final expression = tokensToString(tokens);
    final formattedResult = formatNumber(result);
    return '$expression = $formattedResult';
  }
}

