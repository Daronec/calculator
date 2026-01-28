import 'package:calc/features/calculator/domain/calculator_engine.dart';
import 'package:calc/features/calculator/domain/units/unit.dart';

/// Модель состояния калькулятора
/// 
/// v1.3: Рефакторинг для устранения семантической путаницы.
/// 
/// ❗ ПРАВИЛА:
/// - inputValue + inputUnit используются ТОЛЬКО до "="
/// - resultValue + resultUnit используются ТОЛЬКО для отображения результата
/// - derived значения НЕ хранятся в state (через DisplayService)
/// - ошибки НЕ хранятся в state (через DisplayService.showError())
class CalculatorStateModel {
  // ===== INPUT =====

  /// Текущее вводимое пользователем значение
  final double inputValue;

  /// Единица ВВОДА (только до "=")
  final Unit inputUnit;

  /// Активный тип расчёта
  final CalculationType mode;

  // ===== RESULT =====

  /// Последний успешный результат (в resultUnit)
  final double? resultValue;

  /// Единица отображения результата
  final Unit resultUnit;

  // ===== UI STATE =====

  /// Пользователь сейчас вводит число
  final bool isEditing;

  /// В состоянии ошибки
  final bool hasError;

  const CalculatorStateModel({
    required this.inputValue,
    required this.inputUnit,
    required this.mode,
    required this.resultUnit,
    this.resultValue,
    this.isEditing = false,
    this.hasError = false,
  });

  /// Создание начального состояния
  /// 
  /// Используется при инициализации калькулятора.
  factory CalculatorStateModel.initial({
    CalculationType mode = CalculationType.simple,
    Unit inputUnit = Unit.meter,
    Unit resultUnit = Unit.meter,
  }) {
    return CalculatorStateModel(
      inputValue: 0.0,
      inputUnit: inputUnit,
      mode: mode,
      resultUnit: resultUnit,
      resultValue: null,
      isEditing: false,
      hasError: false,
    );
  }

  /// Создание копии с изменёнными полями
  CalculatorStateModel copyWith({
    double? inputValue,
    Unit? inputUnit,
    CalculationType? mode,
    double? resultValue,
    Unit? resultUnit,
    bool? isEditing,
    bool? hasError,
  }) {
    return CalculatorStateModel(
      inputValue: inputValue ?? this.inputValue,
      inputUnit: inputUnit ?? this.inputUnit,
      mode: mode ?? this.mode,
      resultValue: resultValue ?? this.resultValue,
      resultUnit: resultUnit ?? this.resultUnit,
      isEditing: isEditing ?? this.isEditing,
      hasError: hasError ?? this.hasError,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalculatorStateModel &&
        other.inputValue == inputValue &&
        other.inputUnit == inputUnit &&
        other.mode == mode &&
        other.resultValue == resultValue &&
        other.resultUnit == resultUnit &&
        other.isEditing == isEditing &&
        other.hasError == hasError;
  }

  @override
  int get hashCode {
    return Object.hash(
      inputValue,
      inputUnit,
      mode,
      resultValue,
      resultUnit,
      isEditing,
      hasError,
    );
  }

  @override
  String toString() {
    return 'CalculatorStateModel('
        'inputValue: $inputValue, '
        'inputUnit: $inputUnit, '
        'mode: $mode, '
        'resultValue: $resultValue, '
        'resultUnit: $resultUnit, '
        'isEditing: $isEditing, '
        'hasError: $hasError'
        ')';
  }
}
