# План рефакторинга CalculatorWM

## Проблема
Файл `calculator_wm.dart` слишком большой (3466 строк), что затрудняет поддержку и расширение функциональности.

## Цель
Разбить `CalculatorWM` на более мелкие, специализированные обработчики для:
1. Уменьшения размера основного файла
2. Улучшения читаемости и поддержки
3. Универсализации работы с единицами измерения
4. Упрощения добавления новых функций

## Структура рефакторинга

### 1. CalculatorUnitHandler
**Назначение:** Универсальный обработчик единиц измерения

**Ответственность:**
- Определение единиц измерения из mainText/secondText
- Нормализация названий единиц
- Установка единиц измерения
- Конвертация между единицами
- Работа с режимом конвертации

**Методы:**
```dart
class CalculatorUnitHandler {
  // Определение единицы из кнопки
  String? detectUnit(String mainText, String secondText, bool isConversionMode);
  
  // Нормализация названия единицы
  String normalizeUnit(String unit);
  
  // Установка единицы измерения
  void setUnit(String unit, double value, CalculatorState state);
  
  // Конвертация единиц
  double? convertUnit(double value, String fromUnit, String toUnit);
  
  // Обработка нажатия кнопки с единицей
  bool handleUnitButton(PropertiesButtonEntity button, CalculatorState state);
}
```

**Файл:** `lib/features/calculator/presentation/screens/calculator/handlers/calculator_unit_handler.dart`

---

### 2. CalculatorInputHandler
**Назначение:** Обработка ввода (цифры, операторы, точки, скобки)

**Ответственность:**
- Обработка цифр
- Обработка операторов (+, -, ×, ÷)
- Обработка десятичной точки
- Обработка скобок
- Обработка смены знака (+/-)
- Работа с составными единицами при вводе

**Методы:**
```dart
class CalculatorInputHandler {
  // Обработка цифры
  void handleDigit(String digit, CalculatorState state);
  
  // Обработка оператора
  void handleOperator(String operator, CalculatorState state);
  
  // Обработка десятичной точки
  void handleDecimalPoint(CalculatorState state);
  
  // Обработка скобок
  void handleParenthesis(String parenthesis, CalculatorState state);
  
  // Обработка смены знака
  void handleSignChange(CalculatorState state);
}
```

**Файл:** `lib/features/calculator/presentation/screens/calculator/handlers/calculator_input_handler.dart`

---

### 3. CalculatorSpecialFunctionsHandler
**Назначение:** Обработка специальных функций (математические, гидравлические, геометрические)

**Ответственность:**
- Тригонометрические функции (sin, cos, tan, arcsin, arccos, arctan)
- Степени и корни (sqrt, pow, x²)
- Логарифмы (ln, log)
- Гидравлические функции (Flow, Velocity, Area, Force)
- Геометрические функции (Circle, Pressure)
- Функции процента
- Константы (π)

**Методы:**
```dart
class CalculatorSpecialFunctionsHandler {
  // Обработка математических функций
  void handleMathFunction(String function, double value, CalculatorState state);
  
  // Обработка гидравлических функций
  void handleHydraulicFunction(String function, double value, CalculatorState state);
  
  // Обработка геометрических функций
  void handleGeometricFunction(String function, double value, CalculatorState state);
  
  // Обработка процента
  void handlePercent(double value, CalculatorState state);
  
  // Обработка константы
  void handleConstant(String constant, CalculatorState state);
  
  // Определение типа функции и вызов соответствующего обработчика
  bool handleSpecialFunction(String mainText, String secondText, CalculatorState state);
}
```

**Файл:** `lib/features/calculator/presentation/screens/calculator/handlers/calculator_special_functions_handler.dart`

---

### 4. CalculatorMemoryHandler
**Назначение:** Обработка операций с памятью

**Ответственность:**
- Store (сохранение в память)
- Rcl (извлечение из памяти)
- M+ (добавление к памяти)
- M- (вычитание из памяти)
- MC (очистка памяти)
- Cost (стоимость единицы и общая стоимость)

**Методы:**
```dart
class CalculatorMemoryHandler {
  // Сохранение в память
  void handleStore(double value, CalculatorState state);
  
  // Извлечение из памяти
  void handleRecall(CalculatorState state);
  
  // Добавление к памяти
  void handleAddToMemory(double value, CalculatorState state);
  
  // Вычитание из памяти
  void handleSubtractFromMemory(double value, CalculatorState state);
  
  // Очистка памяти
  void handleClearMemory(CalculatorState state);
  
  // Сохранение стоимости единицы (Store + 0)
  void handleStoreCost(double costPerUnit, CalculatorState state);
  
  // Вычисление общей стоимости (Conv + 0)
  void handleCalculateCost(double quantity, CalculatorState state);
  
  // Обновление индикатора памяти
  void updateMemoryIndicator(CalculatorState state);
}
```

**Файл:** `lib/features/calculator/presentation/screens/calculator/handlers/calculator_memory_handler.dart`

---

### 5. CalculatorCompositeUnitsHandler
**Назначение:** Обработка составных единиц (Feet/Inch с дробями)

**Ответственность:**
- Обработка кнопки Feet
- Обработка кнопки Inch
- Создание составных единиц
- Ввод дробей
- Конвертация между Feet и Inch

**Методы:**
```dart
class CalculatorCompositeUnitsHandler {
  // Обработка кнопки Feet
  void handleFeet(CalculatorState state);
  
  // Обработка кнопки Inch
  void handleInch(CalculatorState state);
  
  // Создание составных единиц
  void createCompositeUnits(double feet, double inches, CalculatorState state);
  
  // Обработка ввода дроби
  void handleFractionInput(String digit, CalculatorState state);
  
  // Конвертация Feet в Inch
  double convertFeetToInch(double feet);
  
  // Проверка, ожидается ли ввод второй единицы
  bool isWaitingForSecondUnit();
}
```

**Файл:** `lib/features/calculator/presentation/screens/calculator/handlers/calculator_composite_units_handler.dart`

---

### 6. CalculatorState
**Назначение:** Состояние калькулятора для передачи между обработчиками

**Структура:**
```dart
class CalculatorState {
  // ValueNotifier для UI
  final ValueNotifier<String> expression;
  final ValueNotifier<String> result;
  final ValueNotifier<String> display;
  final ValueNotifier<String> currentUnit;
  final ValueNotifier<String> leftUnitDisplay;
  final ValueNotifier<String> rightUnitDisplay;
  final ValueNotifier<bool> isConversionMode;
  final ValueNotifier<String> memoryIndicator;
  final ValueNotifier<String> error;
  
  // Сервисы
  final ICalculatorExpressionService expressionService;
  final ICompositeUnitsService compositeUnitsService;
  final IUnitConversionService unitConversionService;
  final ISpecialFunctionsService functionsService;
  final ICalculatorMemoryService memoryService;
  final ICalculatorDisplayService displayService;
  final IPipeBendService pipeBendService;
  final IPipeDataService pipeDataService;
  final IHydraulicsService hydraulicsService;
  final IFittingRadiiService fittingRadiiService;
  final IAngleConversionService angleConversionService;
  
  // Обработчики
  final CalculatorPipeFunctionsHandler pipeFunctionsHandler;
  final CalculatorDisplayUpdater displayUpdater;
  
  // Вспомогательные методы
  double getCurrentNumericInput();
  String formatResult(double value);
  void updateDisplay();
  void setError(String message);
  void clearError();
}
```

**Файл:** `lib/features/calculator/presentation/screens/calculator/handlers/calculator_state.dart`

---

## Порядок рефакторинга

### Этап 1: Создание CalculatorState
1. Создать класс `CalculatorState`
2. Перенести все ValueNotifier и сервисы в состояние
3. Добавить вспомогательные методы

### Этап 2: Создание CalculatorUnitHandler
1. Создать класс `CalculatorUnitHandler`
2. Вынести логику обработки единиц измерения из `handleButtonPress`
3. Создать универсальный метод `handleUnitButton`
4. Интегрировать в `CalculatorWM`

### Этап 3: Создание CalculatorInputHandler
1. Создать класс `CalculatorInputHandler`
2. Вынести логику обработки ввода (цифры, операторы, точки)
3. Интегрировать в `CalculatorWM`

### Этап 4: Создание CalculatorMemoryHandler
1. Создать класс `CalculatorMemoryHandler`
2. Вынести логику работы с памятью
3. Интегрировать в `CalculatorWM`

### Этап 5: Создание CalculatorCompositeUnitsHandler
1. Создать класс `CalculatorCompositeUnitsHandler`
2. Вынести логику работы с составными единицами
3. Интегрировать в `CalculatorWM`

### Этап 6: Создание CalculatorSpecialFunctionsHandler
1. Создать класс `CalculatorSpecialFunctionsHandler`
2. Вынести логику специальных функций из `_handleSpecialFunction`
3. Интегрировать в `CalculatorWM`

### Этап 7: Рефакторинг CalculatorWM
1. Упростить `handleButtonPress` - использовать обработчики
2. Удалить дублирующийся код
3. Упростить методы `_handle*Function`

---

## Преимущества рефакторинга

1. **Уменьшение размера:** `CalculatorWM` сократится с 3466 до ~800-1000 строк
2. **Улучшение читаемости:** Каждый обработчик отвечает за свою область
3. **Упрощение тестирования:** Каждый обработчик можно тестировать отдельно
4. **Универсальность:** `CalculatorUnitHandler` можно использовать для любых единиц измерения
5. **Расширяемость:** Легко добавлять новые функции и единицы измерения
6. **Разделение ответственности:** Каждый класс имеет четкую область ответственности

---

## Пример использования после рефакторинга

```dart
@override
void handleButtonPress(PropertiesButtonEntity button) {
  _clearError();
  final mainText = button.mainText;
  final secondText = button.secondText;
  
  // Создаем состояние для передачи обработчикам
  final state = CalculatorState(
    expression: expression,
    result: result,
    display: display,
    currentUnit: currentUnit,
    // ... остальные поля
  );
  
  // Обработка Conv
  if (mainText == 'Conv' || secondText == 'Conv') {
    toggleConversionMode();
    return;
  }
  
  // Обработка единиц измерения
  if (_unitHandler.handleUnitButton(button, state)) {
    return;
  }
  
  // Обработка ввода
  if (_inputHandler.handleButton(button, state)) {
    return;
  }
  
  // Обработка памяти
  if (_memoryHandler.handleButton(button, state)) {
    return;
  }
  
  // Обработка составных единиц
  if (_compositeUnitsHandler.handleButton(button, state)) {
    return;
  }
  
  // Обработка специальных функций
  if (_specialFunctionsHandler.handleSpecialFunction(mainText, secondText, state)) {
    return;
  }
  
  // Обработка функций труб
  if (_pipeFunctionsHandler.handleButton(button, state)) {
    return;
  }
}
```

---

## Миграция существующего кода

1. **Постепенная миграция:** Рефакторинг выполняется поэтапно, без полной переписи
2. **Сохранение функциональности:** Все существующие тесты должны продолжать работать
3. **Обратная совместимость:** Интерфейс `ICalculatorWM` остается неизменным
4. **Тестирование:** После каждого этапа запускать все тесты

---

## Оценка времени

- **Этап 1:** 2-3 часа
- **Этап 2:** 3-4 часа
- **Этап 3:** 2-3 часа
- **Этап 4:** 2-3 часа
- **Этап 5:** 2-3 часа
- **Этап 6:** 4-5 часов
- **Этап 7:** 3-4 часа

**Итого:** 18-25 часов работы

---

## Риски и митигация

1. **Риск:** Нарушение существующей функциональности
   - **Митигация:** Поэтапная миграция с тестированием после каждого этапа

2. **Риск:** Увеличение сложности из-за множества классов
   - **Митигация:** Четкое разделение ответственности и документация

3. **Риск:** Проблемы с производительностью из-за дополнительных слоев
   - **Митигация:** Минимальные накладные расходы, использование прямых вызовов методов

