import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';

/// Spy для CalculatorDisplayService (только для тестирования)
/// 
/// Используется для проверки причинно-следственных контрактов между WM и Display.
/// 
/// НЕ используется в production коде.
class DisplaySpy implements ICalculatorDisplayService {
  /// Количество вызовов updateMainResult
  int mainUpdates = 0;
  
  /// Количество вызовов showError
  int errorUpdates = 0;
  
  /// Количество вызовов updateSecondaryValues
  int secondaryUpdates = 0;
  
  /// Количество вызовов clearSecondaryValues
  int clearSecondaryCalls = 0;
  
  /// История вызовов updateMainResult
  final List<({double value, String unit})> mainUpdateHistory = [];
  
  /// История вызовов showError
  final List<String> errorHistory = [];
  
  /// История вызовов updateSecondaryValues
  final List<List<DerivedSection>> secondaryUpdateHistory = [];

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
    mainUpdates++;
    mainUpdateHistory.add((value: value, unit: unit));
  }

  @override
  void showError(String message) {
    errorUpdates++;
    errorHistory.add(message);
  }

  @override
  void updateSecondaryValues(List<DerivedSection> sections) {
    secondaryUpdates++;
    secondaryUpdateHistory.add(sections);
  }

  @override
  void clearSecondaryValues() {
    clearSecondaryCalls++;
  }
  
  /// Сбросить счетчики
  void reset() {
    mainUpdates = 0;
    errorUpdates = 0;
    secondaryUpdates = 0;
    clearSecondaryCalls = 0;
    mainUpdateHistory.clear();
    errorHistory.clear();
    secondaryUpdateHistory.clear();
  }
  
  /// Проверить, что updateMainResult был вызван ровно N раз
  bool wasMainUpdatedExactly(int times) {
    return mainUpdates == times;
  }
  
  /// Проверить, что showError был вызван ровно N раз
  bool wasErrorShownExactly(int times) {
    return errorUpdates == times;
  }
  
  /// Проверить, что updateMainResult не был вызван
  bool wasMainNotUpdated() {
    return mainUpdates == 0;
  }
  
  /// Проверить, что showError не был вызван
  bool wasErrorNotShown() {
    return errorUpdates == 0;
  }

  // Реализация остальных методов интерфейса (заглушки для тестов)
  @override
  String formatResult(double value) => value.toString();

  @override
  String formatCompositeUnits(
    double feet,
    double inches,
    double numerator,
    double denominator,
  ) => '';

  @override
  String formatFraction(double numerator, double denominator) => '';

  @override
  void updateDisplay() {
    // Заглушка для тестов
  }

  @override
  String getDisplayString() => '';

  @override
  void setDisplayString(String value) {
    // Заглушка для тестов
  }

  @override
  void clearDisplay() {
    // Заглушка для тестов
    _resultKind = DisplayResultKind.arithmetic;
  }
}

