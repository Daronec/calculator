import '../errors/calculation_error.dart';

/// Централизованный валидатор входных данных для расчетов
/// 
/// ❗ ПРАВИЛО: Валидация должна быть в одном месте — внутри Engine
/// Никакие некорректные данные не должны доходить до формул
class CalculationValidator {
  /// Требует, чтобы значение было положительным (> 0)
  static void requirePositive(double value, String name) {
    if (value <= 0) {
      throw CalculationError.invalidValue(
        '$name must be > 0 (got $value)',
      );
    }
  }

  /// Требует, чтобы значение было неотрицательным (>= 0)
  static void requireNonNegative(double value, String name) {
    if (value < 0) {
      throw CalculationError.invalidValue(
        '$name must be ≥ 0 (got $value)',
      );
    }
  }

  /// Требует, чтобы значение было конечным (не NaN, не Infinity)
  static void requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw CalculationError.invalidValue(
        '$name must be finite (got $value)',
      );
    }
  }
}
