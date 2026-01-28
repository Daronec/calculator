/// {@template conv_mode.class}
/// Режим работы кнопки Conv.
///
/// В Pipe Trades Pro Conv = модификатор поведения кнопок:
/// - Unit Conversion (mm → m, lb → kg)
/// - Result Cycle (Flow / Travel / TO / Pressure)
///
/// Это два разных механизма, которые нужно явно разделить.
/// {@endtemplate}
enum ConvMode {
  /// Conv не активен
  none,

  /// Режим конвертации единиц измерения (mm → m, lb → kg)
  unitConversion,

  /// Режим циклирования результатов (Flow, Travel, TO, Pressure)
  resultCycle,
}

/// {@template conv_mode_extension.class}
/// Расширения для ConvMode.
/// {@endtemplate}
extension ConvModeExtension on ConvMode {
  /// Переключить режим Conv (циклическое переключение)
  ///
  /// none → unitConversion → resultCycle → none
  ConvMode toggle() {
    switch (this) {
      case ConvMode.none:
        return ConvMode.unitConversion;
      case ConvMode.unitConversion:
        return ConvMode.resultCycle;
      case ConvMode.resultCycle:
        return ConvMode.none;
    }
  }

  /// Проверка, активен ли какой-либо режим Conv
  bool get isActive => this != ConvMode.none;

  /// Проверка, активен ли режим конвертации единиц
  bool get isUnitConversion => this == ConvMode.unitConversion;

  /// Проверка, активен ли режим циклирования результатов
  bool get isResultCycle => this == ConvMode.resultCycle;
}
