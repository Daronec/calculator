/// {@template draft_fraction.class}
/// Черновик дроби для ввода.
///
/// Используется для сбора дробного числа от пользователя
/// перед коммитом в токены (конвертация в double).
/// {@endtemplate}
class DraftFraction {
  /// Целая часть
  final int whole;

  /// Числитель
  final int numerator;

  /// Знаменатель
  final int denominator;

  /// {@macro draft_fraction.class}
  const DraftFraction(this.whole, this.numerator, this.denominator);

  /// Конвертировать в double (базовая единица для вычислений)
  double toDouble() {
    return whole + numerator / denominator;
  }

  /// Проверить, валидна ли дробь
  bool get isValid => denominator > 0 && numerator >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DraftFraction &&
          runtimeType == other.runtimeType &&
          whole == other.whole &&
          numerator == other.numerator &&
          denominator == other.denominator;

  @override
  int get hashCode => whole.hashCode ^ numerator.hashCode ^ denominator.hashCode;

  @override
  String toString() {
    if (whole == 0) {
      return '$numerator/$denominator';
    }
    if (numerator == 0) {
      return whole.toString();
    }
    return '$whole $numerator/$denominator';
  }
}

