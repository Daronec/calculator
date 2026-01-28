import 'field.dart';

/// {@template validators.class}
/// Базовые валидаторы для полей калькулятора.
/// 
/// Все валидаторы работают в базовых единицах.
/// {@endtemplate}
class Validators {
  /// Проверка минимального значения
  /// 
  /// Возвращает ошибку, если значение меньше [min] в базовых единицах.
  static FieldValidator min(double min) {
    return (value) => value.inBase < min
        ? 'Минимальное значение: $min'
        : null;
  }

  /// Проверка максимального значения
  /// 
  /// Возвращает ошибку, если значение больше [max] в базовых единицах.
  static FieldValidator max(double max) {
    return (value) => value.inBase > max
        ? 'Максимальное значение: $max'
        : null;
  }

  /// Проверка положительного значения
  /// 
  /// Возвращает ошибку, если значение меньше или равно нулю.
  static FieldValidator positive() {
    return (value) => value.inBase <= 0
        ? 'Значение должно быть больше 0'
        : null;
  }

  /// Проверка неотрицательного значения
  /// 
  /// Возвращает ошибку, если значение меньше нуля.
  static FieldValidator nonNegative() {
    return (value) => value.inBase < 0
        ? 'Значение не может быть отрицательным'
        : null;
  }
}

