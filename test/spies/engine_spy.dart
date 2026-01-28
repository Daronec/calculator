import 'package:calc/features/calculator/domain/calculator_engine.dart';

/// Spy для CalculatorEngine (только для тестирования)
/// 
/// Используется для проверки причинно-следственных контрактов между WM и Engine.
/// 
/// НЕ используется в production коде.
class EngineSpy implements CalculatorEngine {
  /// Количество вызовов метода calculate
  int calculateCalls = 0;
  
  /// Последний переданный input
  CalculationInput? lastInput;
  
  /// История всех вызовов
  final List<CalculationInput> callHistory = [];
  
  /// Результат, который должен быть возвращен (для мокирования)
  CalculationResult? mockResult;
  
  EngineSpy({this.mockResult});

  @override
  CalculationResult calculate(CalculationInput input) {
    calculateCalls++;
    lastInput = input;
    callHistory.add(input);
    
    // Возвращаем мокированный результат или успешный по умолчанию
    return mockResult ?? CalculationResult.success(
      valueSI: 0.0,
      type: input.type,
    );
  }
  
  /// Сбросить счетчики
  void reset() {
    calculateCalls = 0;
    lastInput = null;
    callHistory.clear();
  }
  
  /// Проверить, что calculate был вызван ровно N раз
  bool wasCalledExactly(int times) {
    return calculateCalls == times;
  }
  
  /// Проверить, что calculate не был вызван
  bool wasNotCalled() {
    return calculateCalls == 0;
  }
}

