/// {@template draft_feet_inch.class}
/// Черновик составных единиц (Feet-Inch) для ввода.
///
/// Используется для сбора составных единиц от пользователя
/// перед коммитом в токены (конвертация в метры).
/// {@endtemplate}
class DraftFeetInch {
  /// Футы
  final int feet;

  /// Дюймы (может быть дробным)
  final double inches;

  /// {@macro draft_feet_inch.class}
  const DraftFeetInch(this.feet, this.inches);

  /// Конвертировать в метры (базовая единица для вычислений)
  double toMeters() {
    final totalInches = feet * 12.0 + inches;
    return totalInches * 0.0254; // 1 дюйм = 0.0254 метра
  }

  /// Проверить, валидны ли значения
  bool get isValid => feet >= 0 && inches >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DraftFeetInch &&
          runtimeType == other.runtimeType &&
          feet == other.feet &&
          inches == other.inches;

  @override
  int get hashCode => feet.hashCode ^ inches.hashCode;

  @override
  String toString() {
    if (inches == 0) {
      return "$feet'";
    }
    if (inches % 1 == 0) {
      return "$feet' ${inches.toInt()}\"";
    }
    return "$feet' ${inches.toStringAsFixed(2)}\"";
  }
}

