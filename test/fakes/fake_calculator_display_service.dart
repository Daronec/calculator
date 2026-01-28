import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';

/// Fake-реализация CalculatorDisplayService для тестирования
/// 
/// Используется в integration и guard-тестах для проверки
/// корректности работы с main result и derived значениями.
class FakeCalculatorDisplayService implements ICalculatorDisplayService {
  /// Главное значение результата
  double? mainValue;

  /// Единица главного результата
  String? mainUnit;

  /// Сообщение об ошибке
  String? errorMessage;

  /// Секции производных значений
  List<DerivedSection>? secondarySections;

  /// Текущий тип результата
  DisplayResultKind _resultKind = DisplayResultKind.arithmetic;

  @override
  void setDisplayResultKind(DisplayResultKind kind) {
    _resultKind = kind;
  }
  
  @override
  DisplayResultKind get displayResultKind => _resultKind;

  @override
  void updateMainResult({
    required double value,
    required String unit,
    DisplayResultKind? kind,
  }) {
    if (kind != null) {
      _resultKind = kind;
    }
    mainValue = value;
    mainUnit = unit;
    errorMessage = null; // ошибка очищается при успешном результате
  }

  @override
  void showError(String message) {
    errorMessage = message;
    mainValue = null;
    mainUnit = null;
    secondarySections = null; // ошибка очищает derived
  }

  @override
  void updateSecondaryValues(List<DerivedSection> sections) {
    secondarySections = List.unmodifiable(sections);
  }

  @override
  void clearSecondaryValues() {
    secondarySections = null;
  }

  // Остальные методы интерфейса (не используются в guard-тестах)
  @override
  String formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  @override
  String formatCompositeUnits(
    double feet,
    double inches,
    double numerator,
    double denominator,
  ) {
    return '$feet\' $inches"';
  }

  @override
  String formatFraction(double numerator, double denominator) {
    return '$numerator/$denominator';
  }

  @override
  void updateDisplay() {
    // Fake implementation
  }

  @override
  String getDisplayString() {
    if (errorMessage != null) {
      return errorMessage!;
    }
    if (mainValue != null) {
      return formatResult(mainValue!);
    }
    return '0';
  }

  @override
  void setDisplayString(String value) {
    // Fake implementation
  }

  @override
  void clearDisplay() {
    mainValue = null;
    mainUnit = null;
    errorMessage = null;
    secondarySections = null;
    _resultKind = DisplayResultKind.arithmetic;
  }
}
