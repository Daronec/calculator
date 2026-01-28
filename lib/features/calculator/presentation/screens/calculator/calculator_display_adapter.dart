import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';
import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_display_controller.dart';

/// Адаптер для подключения CalculatorDisplayController к существующему DisplayService
/// 
/// Обновляет DisplayController при вызовах DisplayService, сохраняя совместимость
/// с существующим кодом.
class CalculatorDisplayAdapter implements ICalculatorDisplayService {
  /// UI-контроллер для уведомления UI
  final CalculatorDisplayController _controller;

  /// Существующий DisplayService (для совместимости)
  final ICalculatorDisplayService _legacyService;

  CalculatorDisplayAdapter({
    required CalculatorDisplayController controller,
    required ICalculatorDisplayService legacyService,
  })  : _controller = controller,
        _legacyService = legacyService;

  @override
  void updateMainResult({
    required double value,
    required String unit,
    DisplayResultKind? kind,
  }) {
    // Обновляем UI-контроллер
    _controller.updateMainResult(value: value, unit: unit);
    
    // Также обновляем legacy service для совместимости
    _legacyService.updateMainResult(value: value, unit: unit, kind: kind);
  }

  @override
  void showError(String message) {
    // Обновляем UI-контроллер
    _controller.showError(message);
    
    // Также обновляем legacy service
    _legacyService.showError(message);
  }

  @override
  void updateSecondaryValues(List<DerivedSection> sections) {
    // Обновляем UI-контроллер
    _controller.updateSecondaryValues(sections);
    
    // Также обновляем legacy service
    _legacyService.updateSecondaryValues(sections);
  }

  @override
  void clearSecondaryValues() {
    // Обновляем UI-контроллер
    _controller.clearSecondaryValues();
    
    // Также обновляем legacy service
    _legacyService.clearSecondaryValues();
  }

  // Делегируем остальные методы в legacy service
  @override
  String formatResult(double value) => _legacyService.formatResult(value);

  @override
  String formatCompositeUnits(
    double feet,
    double inches,
    double numerator,
    double denominator,
  ) =>
      _legacyService.formatCompositeUnits(
        feet,
        inches,
        numerator,
        denominator,
      );

  @override
  String formatFraction(double numerator, double denominator) =>
      _legacyService.formatFraction(numerator, denominator);

  @override
  void updateDisplay() => _legacyService.updateDisplay();

  @override
  String getDisplayString() => _legacyService.getDisplayString();

  @override
  void setDisplayString(String value) {
    // Обновляем UI-контроллер (для отображения при вводе)
    _controller.setDisplayString(value);
    
    // Также обновляем legacy service для совместимости
    _legacyService.setDisplayString(value);
  }

  @override
  void clearDisplay() => _legacyService.clearDisplay();
  
  @override
  void setDisplayResultKind(DisplayResultKind kind) {
    _legacyService.setDisplayResultKind(kind);
  }
  
  @override
  DisplayResultKind get displayResultKind => _legacyService.displayResultKind;
}
