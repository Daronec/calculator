# 🚀 План массового восстановления расчётов

**Важно:** У нас уже есть **универсальная система**, которая работает автоматически!

---

## ✅ Ключевое понимание

### ❌ НЕ нужно создавать:

- Отдельные экраны для каждого расчёта
- `CalculatorConfig` классы
- Отдельные WM для каждого расчёта
- Отдельные routes

### ✅ Достаточно:

1. Создать `Calculator` в `core/calculators/`
2. Зарегистрировать в `CalculatorRegistry`
3. Связать с `CalculationSubcategory` в `_calculatorIdMap`

**Всё остальное работает автоматически!**

---

## 📊 Текущий статус

### ✅ Уже работают (4 расчёта):

1. **Electrical** (`electrical`)
   - ✅ Calculator: `ElectricalCalculator`
   - ✅ Зарегистрирован
   - ✅ Связан с `electricalCalculations`
   - ✅ UI работает автоматически

2. **HVAC Air Flow** (`hvac_air_flow`)
   - ✅ Calculator: `AirFlowCalculator`
   - ✅ Зарегистрирован
   - ✅ Связан с `hvacAirFlow`
   - ✅ UI работает автоматически

3. **HVAC Fan Selection** (`hvac_fan_selection`)
   - ✅ Calculator: `FanSelectionCalculator`
   - ✅ Зарегистрирован
   - ✅ Связан с 3 подкатегориями
   - ✅ UI работает автоматически

4. **HVAC Duct Network** (`duct_network`) — ⚠️ **НЕ ЗАРЕГИСТРИРОВАН**
   - ✅ Calculator: `DuctNetworkCalculator` (существует!)
   - ❌ НЕ зарегистрирован в `CalculatorRegistry`
   - ❌ НЕ связан с `CalculationSubcategory`

---

## 🎯 План восстановления (по приоритетам)

### Приоритет 1: Зарегистрировать существующие калькуляторы

#### 1.1 DuctNetworkCalculator

**Проблема:** Существует, но не зарегистрирован

**Решение:**
1. Добавить в `CalculatorRegistry.all`
2. Связать с подходящей `CalculationSubcategory` (если есть)

**Файл:** `lib/core/calculators/calculator_registry.dart`

```dart
// ⚠️ ВНИМАНИЕ: DuctNetworkCalculator требует DuctNetwork в конструкторе
// Это сложный калькулятор, возможно нужен отдельный подход
```

---

### Приоритет 2: HVAC (2 расчёта)

#### 2.1 Вентиляция чердака (`hvacAtticVentilation`)

**Шаги:**
1. Создать `AtticVentilationCalculator` в `lib/core/calculators/hvac/`
2. Зарегистрировать в `CalculatorRegistry` с ID `'hvac_attic_ventilation'`
3. Добавить в `_calculatorIdMap`: `hvacAtticVentilation: 'hvac_attic_ventilation'`

**Формула:** (нужно уточнить из требований)

---

#### 2.2 Оценщик отопления (`hvacHeatingEstimator`)

**Шаги:**
1. Создать `HeatingEstimatorCalculator` в `lib/core/calculators/hvac/`
2. Зарегистрировать в `CalculatorRegistry` с ID `'hvac_heating_estimator'`
3. Добавить в `_calculatorIdMap`: `hvacHeatingEstimator: 'hvac_heating_estimator'`

**Формула:** (нужно уточнить из требований)

---

### Приоритет 3: Construction (12 расчётов)

**Примеры:**
- Площадь прямоугольника
- Площадь треугольника
- Объем параллелепипеда
- и т.д.

**План:** Создать по одному `Calculator` для каждого расчёта

**Шаблон:**

```dart
// lib/core/calculators/construction/rectangle_area_calculator.dart
class RectangleAreaCalculator implements Calculator {
  static const _length = FieldId('length');
  static const _width = FieldId('width');

  @override
  CalculatorSchema get schema => CalculatorSchema(
    title: 'Площадь прямоугольника',
    fields: [
      Field(
        id: _length,
        label: 'Длина',
        quantity: Quantity.length,
        defaultUnit: LengthUnits.meter,
        required: true,
        validators: [Validators.positive()],
      ),
      Field(
        id: _width,
        label: 'Ширина',
        quantity: Quantity.length,
        defaultUnit: LengthUnits.meter,
        required: true,
        validators: [Validators.positive()],
      ),
    ],
  );

  @override
  List<CalculationResult> calculate(Map<FieldId, UnitValue> input) {
    final length = input[_length]!.inBase;
    final width = input[_width]!.inBase;
    final area = length * width;

    return [
      CalculationResult(
        label: 'Площадь',
        value: UnitValue(area, AreaUnits.squareMeter),
      ),
    ];
  }
}
```

---

### Приоритет 4: Converters (15 расчётов)

**Особенность:** Конвертеры — это не расчёты, а преобразования единиц

**Вопрос:** Нужны ли они как отдельные калькуляторы, или достаточно существующего конвертера единиц?

---

## 📝 Шаблон для нового Calculator

### Минимальный шаблон:

```dart
import '../calculator.dart';
import '../field.dart';
import '../field_id.dart';
import '../result.dart';
import '../schema.dart';
import '../../units/quantities/...';
import '../../units/quantity.dart';
import '../../units/unit_value.dart';
import '../validators.dart';

/// {@template my_calculator.class}
/// Описание калькулятора.
/// {@endtemplate}
class MyCalculator implements Calculator {
  static const _field1 = FieldId('field1');
  static const _field2 = FieldId('field2');

  @override
  CalculatorSchema get schema => CalculatorSchema(
    title: 'Название калькулятора',
    fields: [
      Field(
        id: _field1,
        label: 'Поле 1',
        quantity: Quantity.length,
        defaultUnit: LengthUnits.meter,
        required: true,
        validators: [
          Validators.positive(),
        ],
      ),
      // ... другие поля
    ],
  );

  @override
  List<CalculationResult> calculate(
    Map<FieldId, UnitValue> input,
  ) {
    // Получаем значения в базовых единицах
    final value1 = input[_field1]!.inBase;
    final value2 = input[_field2]!.inBase;

    // Формула
    final result = value1 * value2;

    return [
      CalculationResult(
        label: 'Результат',
        value: UnitValue(
          result,
          SomeUnits.unit,
        ),
      ),
    ];
  }
}
```

---

## ✅ Чеклист для каждого расчёта

- [ ] Создан `Calculator` в `core/calculators/{category}/`
- [ ] Реализует интерфейс `Calculator`
- [ ] `schema` содержит все поля
- [ ] `calculate()` работает корректно
- [ ] Зарегистрирован в `CalculatorRegistry.all` с уникальным ID
- [ ] Добавлен в `_calculatorIdMap` в `CalculationSubcategory`
- [ ] Проверено: `subcategory.calculator != null`
- [ ] Ручной тест: ввод → расчёт → результат

---

## 🚨 Важно: НЕ нужно создавать

- ❌ Отдельные экраны (`*_screen.dart`) — используется `CalculationScreen`
- ❌ Отдельные WM (`*_wm.dart`) — используется `CalculatorRunnerWM`
- ❌ `CalculatorConfig` классы — используется `Calculator.schema`
- ❌ Отдельные routes — используется `CalculationRoute`

**Всё это уже работает универсально!**

---

## 📊 Статус восстановления

| Категория | Всего | Реализовано | Осталось | Приоритет |
|-----------|-------|-------------|----------|-----------|
| Electrical | 1 | 1 (100%) | 0 | ✅ Готово |
| HVAC | 6 | 3 (50%) | 3 | 🔥 Высокий |
| Phone Measurements | 6 | 0 (0%) | 6 | 🟡 Средний |
| Converters | 15 | 0 (0%) | 15 | 🟡 Средний |
| Construction | 12 | 0 (0%) | 12 | 🔥 Высокий |
| **ИТОГО** | **40** | **4 (10%)** | **36** | |

---

## 🎯 Следующие шаги (конкретные действия)

### Шаг 1: Проверить существующие калькуляторы

- [ ] `DuctNetworkCalculator` — зарегистрировать (если возможно)
- [ ] Проверить, есть ли другие незарегистрированные калькуляторы

### Шаг 2: HVAC (2 расчёта)

- [ ] Создать `AtticVentilationCalculator`
- [ ] Создать `HeatingEstimatorCalculator`
- [ ] Зарегистрировать оба
- [ ] Связать с `CalculationSubcategory`

### Шаг 3: Construction (начинаем с простых)

- [ ] Площадь прямоугольника
- [ ] Площадь треугольника
- [ ] Объем параллелепипеда
- [ ] И т.д.

---

## 🧠 Формула успеха

```
Calculator (core) 
  → CalculatorRegistry 
  → CalculationSubcategory._calculatorIdMap 
  → CalculationScreen 
  → CalculatorRunnerScreen (автоматически)
```

**3 шага = живой расчёт!**
