import 'package:flutter/foundation.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/input_mode_type.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/fraction_input_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/expression_input_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';

/// {@template input_mode_router.class}
/// Роутер режимов ввода — ключевой узел архитектуры.
///
/// Решает: "Это дробь или арифметика?"
///
/// ❗ Правило: Ни один controller не переключает режим сам.
/// Только InputModeRouter имеет право менять режим.
/// {@endtemplate}
class InputModeRouter {
  final ValueNotifier<InputModeType> mode;
  final FractionInputController fraction;
  final ExpressionInputController expression;
  final void Function(DisplayResultKind)? setDisplayResultKindCallback;

  InputModeRouter({
    required this.mode,
    required this.fraction,
    required this.expression,
    // ❗ УДАЛЕНО: calculateCallback - теперь FSM управляет lifecycle через expression.onEquals()
    this.setDisplayResultKindCallback,
  });

  // ===== EVENTS =====

  /// Обработка ввода цифры
  ///
  /// Направляет ввод в соответствующий контроллер в зависимости от режима.
  Future<void> onDigit(String d) async {
    if (mode.value == InputModeType.fraction) {
      fraction.onDigit(d); // fraction.onDigit не async
    } else {
      await expression.onDigit(d);
    }
  }

  /// Обработка дробной черты `/`
  ///
  /// `/` — ЕДИНСТВЕННЫЙ триггер активации режима дроби.
  /// После этого все цифры идут в FractionInputController.
  ///
  /// ❗ ПРАВИЛО: Если в expression уже есть число → это оператор деления, не дробь.
  void onSlash({String? currentExpression}) {
    // ⚠️ ЗАЩИТНЫЙ ASSERT: В режиме дроби `/` не должен вызываться повторно
    assert(
      mode.value != InputModeType.fraction,
      'onSlash() called in fraction mode. This may indicate a logic error.',
    );
    
    // Если в выражении уже есть число → это оператор деления
    if (currentExpression != null &&
        currentExpression.isNotEmpty &&
        currentExpression != '0' &&
        RegExp(r'\d').hasMatch(currentExpression)) {
      // Это оператор деления → обрабатываем как оператор
      expression.onOperator('/');
      return;
    }
    
    // Иначе → это дробная черта
    mode.value = InputModeType.fraction;
    fraction.onSlash();
  }

  /// Обработка оператора
  ///
  /// `÷` НИКОГДА не дробь — всегда оператор деления.
  /// Все операторы (`+`, `−`, `×`, `÷`, `/`) обрабатываются как арифметические.
  ///
  /// 🔥 КРИТИЧЕСКИ ВАЖНО: После любого оператора (включая скобки `(` и `)`)
  /// система ДОЛЖНА быть в режиме expression, чтобы последующие цифры
  /// попадали в expression, а не в fraction/feet-inch буферы.
  Future<void> onOperator(String op) async {
    // ⚠️ ЗАЩИТНЫЙ ASSERT: `/` должен идти через onSlash(), не через onOperator()
    assert(
      op != '/',
      'Slash "/" must go through onSlash(), not onOperator(). '
      'This is an architectural error.',
    );
    // 🔥 КРИТИЧЕСКИ ВАЖНО: Скобки `(` и `)` должны быть operator, не service
    // Примечание: Режим будет установлен в expression ниже, поэтому не проверяем его здесь
    // Этот assert только проверяет, что скобки правильно маршрутизированы как operator
    
    // 🔥 КРИТИЧЕСКИ ВАЖНО: После оператора ВСЕГДА переходим в режим expression
    // Это гарантирует, что последующие цифры попадут в expression, а не в fraction
    
    // Сбрасываем fraction buffer, если он был активен
    // (оператор означает, что мы выходим из режима дроби)
    if (mode.value == InputModeType.fraction) {
      fraction.reset();
    }
    
    // Устанавливаем режим expression (после сброса fraction)
    mode.value = InputModeType.expression;
    
    // ÷ НИКОГДА не дробь
    // Скобки добавляются в expression как операторы
    await expression.onOperator(op);
  }

  /// Обработка равенства `=`
  ///
  /// Если в режиме дроби:
  /// 1. Финализирует дробь в double
  /// 2. Переключает режим в expression
  /// 3. Устанавливает значение в expression
  ///
    /// Если в режиме expression:
    /// Вычисляет выражение через FSM (expression.onEquals()).
  Future<void> onEquals() async {
    if (mode.value == InputModeType.fraction) {
      final value = fraction.finalize();
      mode.value = InputModeType.expression;
      expression.setValue(value);
      
      // ⚠️ КРИТИЧЕСКИ ВАЖНО: Сбрасываем контекст отображения после дроби
      // Это предотвращает "залипание дробного режима"
      setDisplayResultKindCallback?.call(DisplayResultKind.arithmetic);
      
      // После установки значения можно сразу вычислить, если нужно
      // Но обычно пользователь продолжит ввод или нажмёт оператор
      return;
    }
    // В режиме expression вычисляем выражение через FSM
    // 🔥 КРИТИЧЕСКИ ВАЖНО: Всегда используем FSM, legacy calculateCallback удалён
    await expression.onEquals();
  }

  /// Сброс режима дроби
  ///
  /// Используется при:
  /// - Нажатии Pipe-кнопок
  /// - Clear / Clear All
  /// - Других действиях, требующих выхода из режима дроби
  void resetFraction() {
    fraction.reset();
    mode.value = InputModeType.expression;
  }

  /// Проверка, активен ли режим дроби
  bool get isFractionMode => mode.value == InputModeType.fraction;
}
