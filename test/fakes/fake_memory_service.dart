import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';

/// Fake-реализация CalculatorMemoryService для тестирования
class FakeMemoryService implements ICalculatorMemoryService {
  String _memoryValue = '';
  String _memoryUnit = '';
  double _accumulativeMemory = 0.0;
  final Map<int, String> _registers = {};
  final Map<int, String> _registerUnits = {};

  @override
  String get memoryValue => _memoryValue;

  @override
  String get memoryUnit => _memoryUnit;

  @override
  double get accumulativeMemory => _accumulativeMemory;

  @override
  void storeToMemory(String value, String unit) {
    _memoryValue = value;
    _memoryUnit = unit;
  }

  @override
  String showStoredValue() {
    return _memoryValue;
  }

  @override
  String recallFromMemory() {
    return _memoryValue;
  }

  @override
  void clearMemory() {
    _memoryValue = '';
    _memoryUnit = '';
  }

  @override
  void addToMemory(double value) {
    _accumulativeMemory += value;
  }

  @override
  void subtractFromMemory(double value) {
    _accumulativeMemory -= value;
  }

  @override
  bool hasMemoryValue() {
    return _memoryValue.isNotEmpty;
  }

  @override
  void storeToRegister(int register, String value, String unit) {
    _registers[register] = value;
    _registerUnits[register] = unit;
  }

  @override
  String recallFromRegister(int register) {
    return _registers[register] ?? '';
  }

  @override
  void clearRegister(int register) {
    _registers.remove(register);
    _registerUnits.remove(register);
  }

  @override
  void clearAllRegisters() {
    _registers.clear();
    _registerUnits.clear();
  }

  @override
  bool hasRegisterValue(int register) {
    return _registers.containsKey(register);
  }

  @override
  String? getRegisterValue(int register) {
    return _registers[register];
  }

  @override
  String? getRegisterUnit(int register) {
    return _registerUnits[register];
  }
}
