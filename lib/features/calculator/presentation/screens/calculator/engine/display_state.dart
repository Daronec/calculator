/// {@template display_kind.enum}
/// Тип отображения на дисплее калькулятора.
///
/// Определяет, КАК отображается значение:
/// - [expression] - обычное выражение как текст ("25/5", "2+3")
/// - [fraction] - дробь (числитель / знаменатель)
/// - [feetInch] - футы и дюймы
/// - [result] - результат вычисления
/// {@endtemplate}
enum DisplayKind {
  /// Обычное выражение как текст
  /// Примеры: "25/5", "2+3", "5×5"
  expression,

  /// Дробь (числитель / знаменатель)
  /// Примеры: 25/5, 3/8
  fraction,

  /// Футы и дюймы
  /// Примеры: 2' 6", 2' 6 3/8"
  feetInch,

  /// Результат вычисления
  /// Примеры: "5", "25"
  result,
}

/// {@template display_state.class}
/// Состояние дисплея калькулятора.
///
/// Описывает, ЧТО реально отображается на дисплее.
/// Используется для логирования и отладки.
///
/// ❗ КРИТИЧЕСКИ ВАЖНО: это состояние отражает РЕАЛЬНОЕ отображение,
/// а не модель данных. Логируем именно это, а не флаги hasFractionInput и т.д.
/// {@endtemplate}
class DisplayState {
  /// Тип отображения
  final DisplayKind kind;

  /// Текст для отображения (для expression и result)
  final String? text;

  /// Числитель дроби (для fraction)
  final double? numerator;

  /// Знаменатель дроби (для fraction)
  final double? denominator;

  /// Значение футов (для feetInch)
  final double? feetValue;

  /// Значение дюймов (для feetInch)
  final double? inchValue;

  const DisplayState._({
    required this.kind,
    this.text,
    this.numerator,
    this.denominator,
    this.feetValue,
    this.inchValue,
  });

  /// Создать состояние для обычного выражения
  factory DisplayState.expression(String value) {
    return DisplayState._(
      kind: DisplayKind.expression,
      text: value,
    );
  }

  /// Создать состояние для результата вычисления
  factory DisplayState.result(String value) {
    return DisplayState._(
      kind: DisplayKind.result,
      text: value,
    );
  }

  /// Создать состояние для дроби
  factory DisplayState.fraction({
    required double numerator,
    required double denominator,
  }) {
    return DisplayState._(
      kind: DisplayKind.fraction,
      numerator: numerator,
      denominator: denominator,
    );
  }

  /// Создать состояние для футов и дюймов
  factory DisplayState.feetInch({
    required double feetValue,
    required double inchValue,
    double? fractionNumerator,
    double? fractionDenominator,
  }) {
    return DisplayState._(
      kind: DisplayKind.feetInch,
      feetValue: feetValue,
      inchValue: inchValue,
      numerator: fractionNumerator,
      denominator: fractionDenominator,
    );
  }

  @override
  String toString() {
    switch (kind) {
      case DisplayKind.expression:
        return 'DisplayState.expression("$text")';
      case DisplayKind.result:
        return 'DisplayState.result("$text")';
      case DisplayKind.fraction:
        return 'DisplayState.fraction($numerator / $denominator)';
      case DisplayKind.feetInch:
        if (numerator != null && denominator != null) {
          return 'DisplayState.feetInch($feetValue\' $inchValue" $numerator/$denominator)';
        }
        return 'DisplayState.feetInch($feetValue\' $inchValue")';
    }
  }
}
