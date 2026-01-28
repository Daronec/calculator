import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_fsm.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_event.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_action.dart';
import 'package:flutter/foundation.dart';

/// {@template expression_input_controller.class}
/// Контроллер ввода арифметических выражений.
///
/// Ответственность:
/// - Обработка операторов `+`, `−`, `×`, `÷`, `/`
/// - Ввод чисел
/// - Вычисление выражений через `=`
/// - AST / RPN
///
/// 📌 `/` здесь — ТОЛЬКО деление
///
/// 🔥 FSM управляет жизненным циклом expression:
/// - очищать ли выражение
/// - продолжать ли от результата
/// - начинать ли новое выражение
/// {@endtemplate}
class ExpressionInputController {
  final ExpressionFSM fsm;
  final ICalculatorExpressionService expression;
  final ValueNotifier<String> display;
  final ValueNotifier<String> expressionValue;

  /// Последний вычисленный результат (используется FSM для продолжения после `=`)
  double? _lastResult;

  ExpressionInputController({
    required this.fsm,
    required this.expression,
    required this.display,
    required this.expressionValue,
  });

  /// Унифицированная точка входа для всех событий
  ///
  /// FSM определяет, что делать с expression, controller выполняет действия
  ///
  /// 🔥 КРИТИЧЕСКИ ВАЖНО: Вычисление происходит по событию, а не по состоянию.
  /// Проверяем, можно ли вычислять ДО того, как FSM изменит состояние.
  Future<void> dispatch(ExpressionEvent event) async {
    // 🔥 ВАЖНО: Проверяем, можно ли вычислять ДО вызова fsm.onEvent()
    // Это гарантирует, что вычисление происходит при ПЕРВОМ `=`
    final canCompute = fsm.canCompute(event);

    // Применяем действия FSM (FSM может изменить состояние)
    final actions = fsm.onEvent(
      event,
      lastResult: _lastResult,
    );

    // Применяем действия, возвращённые FSM
    for (final action in actions) {
      _apply(action);
    }

    // 🔥 ВАЖНО: Вычисляем по событию, а не по состоянию
    // Если canCompute был true ДО изменения состояния, вычисляем сейчас
    if (canCompute) {
      await _handleEquals();
      // 🔥 КРИТИЧЕСКИ ВАЖНО: После _handleEquals() НЕ обновляем display,
      // так как _handleEquals() уже установил результат в display.value
      // Обновляем только expressionValue для синхронизации
      expressionValue.value = expression.currentExpression;
      return;
    }

    // Для всех остальных событий обновляем отображение
    expressionValue.value = expression.currentExpression;
    display.value = expression.currentExpression;
  }

  /// Форматировать значение для expression (целые числа без .0)
  String _formatValueForExpression(double value) {
    // Если число целое, возвращаем без десятичной части
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  /// Применить действие, возвращённое FSM
  void _apply(ExpressionAction action) {
    switch (action) {
      case ClearExpression():
        expression.clearExpression();
        break;

      case AppendDigit(:final digit):
        expression.addCharacter(digit);
        break;

      case AppendOperator(:final operator):
        // Нормализуем `÷` в `/` для внутреннего представления
        // Скобки `(` и `)` остаются как есть - они часть выражения
        final normalized = (operator == '÷') ? '/' : operator;
        expression.addCharacter(normalized);
        break;

      case SetExpressionValue(:final value):
        // 🔥 КРИТИЧЕСКИ ВАЖНО: Форматируем целые числа без .0
        // Expression хранит число в каноническом виде (3, а не 3.0)
        final formattedValue = _formatValueForExpression(value);
        expression.setExpression(formattedValue);
        break;

      case NoOp():
        // Ничего не делаем
        break;
    }
  }

  /// Обработка вычисления выражения
  ///
  /// 🔥 КРИТИЧЕСКИ ВАЖНО: Вычисление происходит при ПЕРВОМ `=`
  /// FSM НЕ считает, считает только controller
  Future<void> _handleEquals() async {
    try {
      final expr = expression.currentExpression;
      if (expr.isEmpty) return;

      final resultStr = await expression.calculate(expr);
      final result = double.tryParse(resultStr);
      _lastResult = result;

      // 🔥 КРИТИЧЕСКИ ВАЖНО: Форматируем результат (целые числа без .0)
      final formattedResult = _formatValueForExpression(result ?? 0.0);

      // Очищаем expression и устанавливаем результат
      expression.clearExpression();
      expression.setExpression(formattedResult);

      // Обновляем отображение
      expressionValue.value = formattedResult;
      display.value = formattedResult;
    } catch (e) {
      // При ошибке отправляем событие в FSM
      fsm.onEvent(const ErrorEvent());
      display.value = 'Error';
      _lastResult = null;
    }
  }

  /// Обработка ввода цифры
  Future<void> onDigit(String d) async {
    await dispatch(DigitEvent(d));
  }

  /// Обработка оператора
  Future<void> onOperator(String op) async {
    await dispatch(OperatorEvent(op));
  }

  /// Вычисление выражения
  Future<void> onEquals() async {
    await dispatch(const EqualsEvent());
  }

  /// Установка значения (например, после финализации дроби)
  void setValue(double v) {
    expression.clearExpression();
    // 🔥 КРИТИЧЕСКИ ВАЖНО: Форматируем целые числа без .0
    final formattedValue = _formatValueForExpression(v);
    expression.setExpression(formattedValue);
    expressionValue.value = formattedValue;
    display.value = formattedValue;
    // Сохраняем результат для FSM
    _lastResult = v;
    // FSM автоматически перейдёт в нужное состояние при следующем событии
  }

  /// Очистка текущего ввода
  void clearEntry() {
    dispatch(const ClearEvent());
    display.value = '0';
  }

  /// Полная очистка
  void clearAll() {
    dispatch(const ClearAllEvent());
    display.value = '0';
    _lastResult = null;
  }

  /// Получить текущее значение выражения
  String get currentExpression => expression.currentExpression;
}
