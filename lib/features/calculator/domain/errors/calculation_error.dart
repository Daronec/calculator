/// Ошибка расчета
/// 
/// Используется для явной передачи ошибок из CalculatorEngine
/// вместо выбрасывания исключений наружу
class CalculationError implements Exception {
  /// Сообщение об ошибке
  final String message;

  CalculationError(this.message);

  /// Ошибка валидации входных данных
  factory CalculationError.invalidValue(String message) =>
      CalculationError('Invalid input: $message');

  /// Неподдерживаемый тип расчета
  factory CalculationError.notSupported(String message) =>
      CalculationError('Not supported: $message');

  @override
  String toString() => message;
}
