/// {@template calculator_memory_service.class}
/// Сервис для работы с памятью калькулятора.
/// Отвечает за сохранение, извлечение и операции с памятью.
/// Поддерживает накопительную память (M+) и регистровую память (M1–M9).
/// {@endtemplate}
abstract interface class ICalculatorMemoryService {
  /// Значение в основной памяти
  String get memoryValue;
  
  /// Единица измерения в основной памяти
  String get memoryUnit;
  
  /// Накопительная память (M+)
  double get accumulativeMemory;
  
  /// Сохранить значение в основную память
  void storeToMemory(String value, String unit);
  
  /// Показать сохраненное значение
  String showStoredValue();
  
  /// Извлечь значение из основной памяти
  String recallFromMemory();
  
  /// Очистить основную память
  void clearMemory();
  
  /// Добавить к накопительной памяти (M+)
  void addToMemory(double value);
  
  /// Вычесть из накопительной памяти (M-)
  void subtractFromMemory(double value);
  
  /// Проверить, есть ли значение в основной памяти
  bool hasMemoryValue();

  /// Сохранить значение в регистр M1–M9
  void storeToRegister(int register, String value, String unit);

  /// Извлечь значение из регистра M1–M9
  String recallFromRegister(int register);

  /// Очистить регистр M1–M9
  void clearRegister(int register);

  /// Очистить все регистры M1–M9
  void clearAllRegisters();

  /// Проверить, есть ли значение в регистре
  bool hasRegisterValue(int register);

  /// Получить значение регистра (для отображения)
  String? getRegisterValue(int register);

  /// Получить единицу измерения регистра
  String? getRegisterUnit(int register);
}

/// {@macro calculator_memory_service.class}
final class CalculatorMemoryService implements ICalculatorMemoryService {
  String _memoryValue = '';
  String _memoryUnit = '';
  double _accumulativeMemory = 0.0;
  
  // Регистровая память M1–M9
  final Map<int, String> _registerValues = {};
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
    print('Сохранено в память: $value $unit');
  }

  @override
  String showStoredValue() {
    if (_memoryValue.isNotEmpty) {
      return '$_memoryValue $_memoryUnit';
    }
    return '';
  }

  @override
  String recallFromMemory() {
    if (_memoryValue.isNotEmpty) {
      print('Извлечено из памяти: $_memoryValue $_memoryUnit');
      return _memoryValue;
    }
    return '0';
  }

  @override
  void clearMemory() {
    _memoryValue = '';
    _memoryUnit = '';
    _accumulativeMemory = 0.0;
    print('Память очищена');
  }

  @override
  void addToMemory(double value) {
    // M+ добавляет к основной памяти (Store), а не к накопительной
    if (_memoryValue.isNotEmpty) {
      final currentValue = double.tryParse(_memoryValue) ?? 0.0;
      final newValue = currentValue + value;
      _memoryValue = newValue.toString();
      print('Добавлено к памяти: $value, новое значение: $_memoryValue');
    } else {
      // Если основной памяти нет, создаем её
      _memoryValue = value.toString();
      print('Создана память со значением: $_memoryValue');
    }
    // Также обновляем накопительную память для совместимости
    _accumulativeMemory += value;
  }

  @override
  void subtractFromMemory(double value) {
    // M- вычитает из основной памяти (Store), а не из накопительной
    if (_memoryValue.isNotEmpty) {
      final currentValue = double.tryParse(_memoryValue) ?? 0.0;
      final newValue = currentValue - value;
      _memoryValue = newValue.toString();
      print('Вычтено из памяти: $value, новое значение: $_memoryValue');
    } else {
      // Если основной памяти нет, создаем её с отрицательным значением
      _memoryValue = (-value).toString();
      print('Создана память со значением: $_memoryValue');
    }
    // Также обновляем накопительную память для совместимости
    _accumulativeMemory -= value;
  }

  @override
  bool hasMemoryValue() {
    return _memoryValue.isNotEmpty;
  }

  @override
  void storeToRegister(int register, String value, String unit) {
    if (register < 1 || register > 9) {
      throw Exception('Регистр должен быть в диапазоне 1-9');
    }
    _registerValues[register] = value;
    _registerUnits[register] = unit;
    print('Сохранено в регистр M$register: $value $unit');
  }

  @override
  String recallFromRegister(int register) {
    if (register < 1 || register > 9) {
      throw Exception('Регистр должен быть в диапазоне 1-9');
    }
    final value = _registerValues[register];
    if (value != null && value.isNotEmpty) {
      print('Извлечено из регистра M$register: $value ${_registerUnits[register] ?? ""}');
      return value;
    }
    return '0';
  }

  @override
  void clearRegister(int register) {
    if (register < 1 || register > 9) {
      throw Exception('Регистр должен быть в диапазоне 1-9');
    }
    _registerValues.remove(register);
    _registerUnits.remove(register);
    print('Регистр M$register очищен');
  }

  @override
  void clearAllRegisters() {
    _registerValues.clear();
    _registerUnits.clear();
    print('Все регистры очищены');
  }

  @override
  bool hasRegisterValue(int register) {
    if (register < 1 || register > 9) {
      return false;
    }
    final value = _registerValues[register];
    return value != null && value.isNotEmpty;
  }

  @override
  String? getRegisterValue(int register) {
    if (register < 1 || register > 9) {
      return null;
    }
    return _registerValues[register];
  }

  @override
  String? getRegisterUnit(int register) {
    if (register < 1 || register > 9) {
      return null;
    }
    return _registerUnits[register];
  }
}
