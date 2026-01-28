/// Трассировка результата от Engine до Display
/// 
/// Используется для проверки причинно-следственной связи:
/// DisplayedValue = format(UnitConversion.fromSI(EngineResult.valueSI, State.resultUnit))
/// 
/// НЕ используется в production коде, только для тестирования и отладки.
class ResultTrace {
  /// Значение из Engine (в SI единицах)
  final double engineValueSI;
  
  /// Отображаемое значение (после unit conversion и formatting)
  final double displayedValue;
  
  /// Единица отображения
  final String displayedUnit;
  
  /// Было ли применено unit conversion
  final bool unitConversionApplied;
  
  /// Было ли применено formatting
  final bool formattingApplied;
  
  const ResultTrace({
    required this.engineValueSI,
    required this.displayedValue,
    required this.displayedUnit,
    this.unitConversionApplied = false,
    this.formattingApplied = false,
  });
  
  /// Создать trace для успешного расчета
  factory ResultTrace.fromEngineResult({
    required double engineValueSI,
    required double displayedValue,
    required String displayedUnit,
    bool unitConversionApplied = true,
    bool formattingApplied = true,
  }) {
    return ResultTrace(
      engineValueSI: engineValueSI,
      displayedValue: displayedValue,
      displayedUnit: displayedUnit,
      unitConversionApplied: unitConversionApplied,
      formattingApplied: formattingApplied,
    );
  }
  
  /// Проверить, что displayedValue соответствует engineValueSI с учетом конвертации
  bool matchesEngineOutput({
    required double expectedDisplayedValue,
    double tolerance = 1e-9,
  }) {
    return (displayedValue - expectedDisplayedValue).abs() < tolerance;
  }
  
  @override
  String toString() {
    return 'ResultTrace('
        'engineSI: $engineValueSI, '
        'displayed: $displayedValue $displayedUnit, '
        'converted: $unitConversionApplied, '
        'formatted: $formattingApplied'
        ')';
  }
}

