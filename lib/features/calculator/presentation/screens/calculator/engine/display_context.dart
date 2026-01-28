import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';

/// {@template display_context.class}
/// Снимок состояния для принятия решений об отображении.
///
/// Это read-only snapshot состояния калькулятора,
/// используемый DisplayPolicy для принятия решений.
/// Не содержит логики, только данные.
/// {@endtemplate}
class DisplayContext {
  /// Текущий режим ввода
  final InputMode inputMode;

  /// Флаг ввода дроби
  final bool hasFractionInput;

  /// Числитель дроби
  final double fractionNumerator;

  /// Знаменатель дроби
  final double fractionDenominator;

  /// Есть ли активная дробь (для отображения)
  final bool hasActiveFraction;

  /// Флаг ввода футов и дюймов
  final bool hasFeetInchInput;

  /// Значение выражения (строка)
  final String expressionValue;

  /// Показывается ли результат (true) или выражение (false)
  final bool isResultShown;

  const DisplayContext({
    required this.inputMode,
    required this.hasFractionInput,
    required this.fractionNumerator,
    required this.fractionDenominator,
    required this.hasFeetInchInput,
    required this.expressionValue,
    required this.isResultShown,
    this.hasActiveFraction = false,
  });
}
