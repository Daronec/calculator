# ЭТАП 1 — Measurement Input (План реализации)

## 📋 Статус: Планирование

**Цель этапа**: Создать единый ввод измерений, который поддерживает:
- Десятичные числа (2.54)
- Строительные дроби (1/2, 3/8, 1/64)
- Фут-дюйм (5'-3 1/2")
- **НЕ ломает** текущий expression / AST

---

## 🔍 Анализ текущей реализации

### Что уже есть:

1. **FractionInput** (`fraction_input.dart`)
   - Модель для ввода дроби
   - Хранит numerator, denominator, isEditingDenominator
   - Используется только в `InputMode.fraction`

2. **CompositeUnitsService** (`composite_units_service.dart`)
   - Обрабатывает фут-дюйм
   - Обрабатывает дроби в составе фут-дюйм
   - Хранит feet, inches, fractionNumerator, fractionDenominator

3. **InputMode** (`input_mode.dart`)
   - `normal` - обычная математика
   - `fraction` - ввод дроби
   - `feetInch` - ввод фут-дюйм
   - `unitConversion` - конвертация единиц

4. **FractionInputPolicy** (`fraction_input_policy.dart`)
   - Обрабатывает ввод дроби через `/`
   - Работает только в `InputMode.fraction`

### Проблемы текущей реализации:

1. ❌ **`/` обрабатывается как оператор** в некоторых случаях
   - В `calculator_input_handler.dart` строка 261: проверка только для `feetInch` режима
   - В обычном режиме `/` = оператор деления

2. ❌ **Нет единого буфера измерений**
   - Логика разбросана между `FractionInput`, `CompositeUnitsService`, `InputMode`
   - Нет единой точки входа для ввода измерений

3. ❌ **Ввод измерений смешан с expression**
   - Цифры пишутся в expression даже при вводе измерений
   - Нет четкого разделения "ввод измерения" vs "математическое выражение"

4. ⚠️ **Decimal mode не поддерживается отдельно**
   - Десятичная точка работает только в expression
   - Нет отдельного режима для ввода десятичных измерений

---

## 🎯 Целевая архитектура (ЭТАП 1)

### 1. Новый объект: MeasurementInputBuffer

```dart
/// Режим ввода измерения
enum MeasurementMode {
  none,        // Обычная математика (expression)
  decimal,     // 2.54
  fraction,    // 1/2, 3/8
  feetInch,    // 5 ft 3-1/2 in
}

/// Буфер ввода измерения
/// 
/// ❗ ПРАВИЛО: Пока активен MeasurementInput → цифры НЕ пишутся в expression
class MeasurementInputBuffer {
  MeasurementMode mode = MeasurementMode.none;
  
  // Сырые строки (ВАЖНО — не double, т.к. могут быть промежуточные состояния)
  String feet = "";        // "5"
  String inches = "";      // "3"
  String numerator = "";   // "1"
  String denominator = ""; // "2"
  String decimal = "";     // "2.54"
  
  Unit? unit;              // ft, in, mm, m (для конвертации)
  FractionResolution resolution = FractionResolution.sixteenth; // 1/16 по умолчанию
  
  /// Измерение полностью введено и готово к парсингу
  bool get isComplete {
    switch (mode) {
      case MeasurementMode.none:
        return false;
      case MeasurementMode.decimal:
        return decimal.isNotEmpty;
      case MeasurementMode.fraction:
        return numerator.isNotEmpty && denominator.isNotEmpty;
      case MeasurementMode.feetInch:
        return (feet.isNotEmpty || inches.isNotEmpty) && 
               (denominator.isEmpty || (numerator.isNotEmpty && denominator.isNotEmpty));
    }
  }
  
  /// Есть ли хотя бы частичный ввод
  bool get hasInput {
    return feet.isNotEmpty || 
           inches.isNotEmpty || 
           numerator.isNotEmpty || 
           denominator.isNotEmpty || 
           decimal.isNotEmpty;
  }
  
  /// Парсинг в double (базовая единица)
  double? parseToDouble() {
    // Реализация парсинга в зависимости от mode
  }
  
  /// Очистка буфера
  void reset() {
    mode = MeasurementMode.none;
    feet = "";
    inches = "";
    numerator = "";
    denominator = "";
    decimal = "";
    unit = null;
  }
}
```

### 2. Интеграция с существующим кодом

#### 2.1. Добавить в CalculatorState

```dart
class CalculatorState {
  // ... существующие поля ...
  
  // НОВОЕ: Буфер ввода измерений
  final MeasurementInputBuffer measurementInput = MeasurementInputBuffer();
}
```

#### 2.2. Изменить CalculatorInputHandler

```dart
bool handleDigit(String digit, CalculatorState state) {
  // ❗ ПРИОРИТЕТ 1: Если активен MeasurementInput, обрабатываем там
  if (state.measurementInput.mode != MeasurementMode.none) {
    return _handleMeasurementDigit(digit, state);
  }
  
  // ❗ ПРИОРИТЕТ 2: Если в режиме fraction (legacy), обрабатываем там
  if (state.numberInputMode == InputMode.fraction) {
    // ... существующая логика ...
  }
  
  // ❗ ПРИОРИТЕТ 3: Обычная обработка в expression
  _addCharacter(digit, state);
  return true;
}

bool _handleMeasurementDigit(String digit, CalculatorState state) {
  final buffer = state.measurementInput;
  
  switch (buffer.mode) {
    case MeasurementMode.decimal:
      buffer.decimal += digit;
      break;
    case MeasurementMode.fraction:
      if (buffer.denominator.isEmpty) {
        buffer.numerator += digit;
      } else {
        buffer.denominator += digit;
      }
      break;
    case MeasurementMode.feetInch:
      // Логика ввода фут-дюйм
      if (buffer.feet.isEmpty && buffer.inches.isEmpty) {
        // Начинаем с футов
        buffer.feet += digit;
      } else if (buffer.inches.isEmpty && !buffer.feet.isEmpty) {
        // Вводим дюймы
        buffer.inches += digit;
      } else if (buffer.denominator.isEmpty) {
        // Вводим числитель дроби
        buffer.numerator += digit;
      } else {
        // Вводим знаменатель дроби
        buffer.denominator += digit;
      }
      break;
    case MeasurementMode.none:
      return false;
  }
  
  state.updateDisplay();
  return true;
}
```

#### 2.3. Изменить обработку `/`

```dart
bool handleOperator(String operator, CalculatorState state) {
  // ❗ КРИТИЧЕСКИ ВАЖНО: `/` в MeasurementInput = дробная черта, НЕ оператор
  if (operator == '/' || operator == '÷') {
    // Проверяем, активен ли MeasurementInput
    if (state.measurementInput.mode != MeasurementMode.none) {
      return _handleMeasurementSlash(state);
    }
    
    // Проверяем, в режиме ли fraction (legacy)
    if (state.numberInputMode == InputMode.fraction) {
      // ... существующая логика ...
    }
    
    // Только если НЕ в режиме измерения, обрабатываем как оператор
    return _handleOperatorAsMath(operator, state);
  }
  
  // Остальные операторы обрабатываем как обычно
  return _handleOperatorAsMath(operator, state);
}

bool _handleMeasurementSlash(CalculatorState state) {
  final buffer = state.measurementInput;
  
  // Если числитель пуст, игнорируем
  if (buffer.numerator.isEmpty) {
    return true; // Игнорируем, но не показываем ошибку
  }
  
  // Если знаменатель уже вводится, игнорируем второй `/`
  if (buffer.denominator.isNotEmpty) {
    return true;
  }
  
  // Переключаемся на ввод знаменателя
  // (для fraction mode это уже сделано, для feetInch - активируем fraction часть)
  if (buffer.mode == MeasurementMode.feetInch) {
    // Активируем дробную часть в составе фут-дюйм
    // (buffer уже в feetInch mode, просто начинаем ввод знаменателя)
  } else if (buffer.mode == MeasurementMode.none) {
    // Активируем fraction mode
    buffer.mode = MeasurementMode.fraction;
  }
  
  state.updateDisplay();
  return true;
}
```

#### 2.4. Изменить обработку единиц измерения

```dart
void handleUnit(Unit unit) {
  // ❗ АКТИВАЦИЯ MeasurementInput при нажатии unit
  if (_state.measurementInput.mode == MeasurementMode.none) {
    // Определяем mode на основе unit
    if (unit.symbol == 'ft' || unit.symbol == 'in') {
      _state.measurementInput.mode = MeasurementMode.feetInch;
    } else if (unit.symbol == 'mm' || unit.symbol == 'm' || unit.symbol == 'cm') {
      _state.measurementInput.mode = MeasurementMode.decimal;
    } else {
      _state.measurementInput.mode = MeasurementMode.decimal; // По умолчанию
    }
  }
  
  _state.measurementInput.unit = unit;
  
  // ... остальная логика ...
}
```

### 3. Парсинг MeasurementInput → double

```dart
double? MeasurementInputBuffer.parseToDouble() {
  switch (mode) {
    case MeasurementMode.none:
      return null;
      
    case MeasurementMode.decimal:
      if (decimal.isEmpty) return null;
      final value = double.tryParse(decimal);
      if (value == null) return null;
      
      // Конвертируем в базовую единицу, если unit установлен
      if (unit != null) {
        return unit!.convertToBase(value);
      }
      return value;
      
    case MeasurementMode.fraction:
      if (numerator.isEmpty || denominator.isEmpty) return null;
      final num = double.tryParse(numerator);
      final den = double.tryParse(denominator);
      if (num == null || den == null || den == 0) return null;
      
      final value = num / den;
      
      // Конвертируем в базовую единицу, если unit установлен
      if (unit != null) {
        return unit!.convertToBase(value);
      }
      return value;
      
    case MeasurementMode.feetInch:
      double totalInches = 0.0;
      
      // Футы → дюймы
      if (feet.isNotEmpty) {
        final feetValue = double.tryParse(feet) ?? 0.0;
        totalInches += feetValue * 12.0;
      }
      
      // Дюймы
      if (inches.isNotEmpty) {
        final inchesValue = double.tryParse(inches) ?? 0.0;
        totalInches += inchesValue;
      }
      
      // Дробная часть дюйма
      if (numerator.isNotEmpty && denominator.isNotEmpty) {
        final num = double.tryParse(numerator) ?? 0.0;
        final den = double.tryParse(denominator) ?? 1.0;
        if (den != 0) {
          totalInches += num / den;
        }
      }
      
      // Конвертируем в базовую единицу (дюймы → метры для метрики, или оставляем дюймы)
      // Это зависит от unit, если установлен
      if (unit != null && unit!.symbol != 'in') {
        // Конвертируем дюймы в unit
        return unit!.convertFromBase(totalInches * 0.0254); // дюймы → метры → unit
      }
      
      return totalInches;
  }
}
```

### 4. Коммит MeasurementInput в expression

```dart
void _commitMeasurementInput(CalculatorState state) {
  final buffer = state.measurementInput;
  
  if (!buffer.hasInput) {
    return;
  }
  
  final value = buffer.parseToDouble();
  if (value == null) {
    return;
  }
  
  // Добавляем значение в expression как число
  state.expressionService.addNumber(value);
  state.expression.value = state.expressionService.currentExpression;
  
  // Очищаем буфер
  buffer.reset();
  
  state.updateDisplay();
}
```

---

## 📝 План реализации (пошагово)

### Шаг 1: Создать MeasurementInputBuffer
- [ ] Создать `measurement_input_buffer.dart`
- [ ] Реализовать `MeasurementMode` enum
- [ ] Реализовать базовые методы (reset, parseToDouble, hasInput, isComplete)

### Шаг 2: Интегрировать в CalculatorState
- [ ] Добавить `measurementInput` в `CalculatorState`
- [ ] Обновить конструктор `CalculatorState`

### Шаг 3: Изменить CalculatorInputHandler
- [ ] Добавить проверку `measurementInput.mode` в `handleDigit`
- [ ] Реализовать `_handleMeasurementDigit`
- [ ] Изменить `handleOperator` для обработки `/` как дробной черты
- [ ] Реализовать `_handleMeasurementSlash`

### Шаг 4: Изменить CalculatorUnitHandler
- [ ] Активировать `MeasurementInput` при нажатии unit
- [ ] Устанавливать `unit` в буфер

### Шаг 5: Реализовать парсинг
- [ ] Реализовать `parseToDouble()` для всех режимов
- [ ] Добавить конвертацию единиц измерения

### Шаг 6: Коммит в expression
- [ ] Реализовать `_commitMeasurementInput`
- [ ] Вызывать при `=`, операторах, Pipe-функциях

### Шаг 7: Обновить отображение
- [ ] Создать `MeasurementDisplayFormatter`
- [ ] Форматировать дроби (1/2, 3/8)
- [ ] Форматировать фут-дюйм (5'-3 1/2")

### Шаг 8: Тестирование
- [ ] Тест: ввод дроби `1/2`
- [ ] Тест: ввод фут-дюйм `5'-3 1/2"`
- [ ] Тест: ввод десятичного `2.54 mm`
- [ ] Тест: `/` не должен быть оператором в режиме измерения
- [ ] Тест: коммит в expression работает корректно

---

## ⚠️ Важные моменты

### 1. Обратная совместимость
- Не ломать существующий `FractionInput` (использовать как fallback)
- Не ломать `CompositeUnitsService` (использовать для отображения)
- Сохранить `InputMode` для legacy кода

### 2. Приоритет обработки
```
1. MeasurementInput (если активен)
2. InputMode.fraction (legacy)
3. InputMode.feetInch (legacy)
4. Обычный expression
```

### 3. `/` как дробная черта
- В `MeasurementInput` → всегда дробная черта
- В `InputMode.fraction` → дробная черта (legacy)
- В `InputMode.normal` → оператор деления

### 4. Очистка буфера
- При `=` → коммит и очистка
- При операторе → коммит и очистка
- При Pipe-функции → коммит и очистка
- При `Clear All` → очистка

---

## 🎯 Результат после ЭТАПА 1

После реализации:

✅ Можно вводить `1/2` (дробь)
✅ Можно вводить `5'-3 1/2"` (фут-дюйм)
✅ Можно вводить `2.54 mm` (десятичное с единицей)
✅ `/` не является оператором в режиме измерения
✅ Gap = `3/32"` будет работать
✅ TO / CUT начнут сходиться с мануалом
✅ Pipe-логика перестанет "плыть"

---

## 📚 Связанные файлы

- `lib/features/calculator/presentation/screens/calculator/engine/measurement_input_buffer.dart` (НОВЫЙ)
- `lib/features/calculator/presentation/screens/calculator/engine/calculator_state.dart` (ИЗМЕНИТЬ)
- `lib/features/calculator/presentation/screens/calculator/engine/calculator_input_handler.dart` (ИЗМЕНИТЬ)
- `lib/features/calculator/presentation/screens/calculator/engine/calculator_unit_handler.dart` (ИЗМЕНИТЬ)
- `lib/features/calculator/presentation/screens/calculator/calculator_wm.dart` (ИЗМЕНИТЬ)
