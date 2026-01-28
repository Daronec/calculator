/// {@template calc_button_kind.class}
/// Тип кнопки калькулятора.
///
/// Определяет природу кнопки и способ её обработки.
/// {@endtemplate}
enum CalcButtonKind {
  /// Цифра (0-9)
  digit,

  /// Бинарный оператор (часть выражения): +, -, ×, ÷
  operator,

  /// Унарная функция (действует на текущее значение): 1/x, √, %, +/-
  unaryFunction,

  /// Константа: π, e
  constant,

  /// Сервисная операция: Clear, Clear All, =
  service,

  /// Единица измерения: м, кг, Па, °C
  unit,

  /// Специальная функция: sin, cos, log
  specialFunction,

  /// Равенство: =
  equals,

  /// Очистка: C, AC, ⌫
  clear,

  /// Память: MC, MR, M+, M-
  memory,
}

