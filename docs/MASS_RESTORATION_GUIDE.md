# 🚀 Массовое восстановление расчётов — Руководство

**Важно:** У нас уже есть **универсальная система**, которая работает автоматически!

---

## ✅ Текущая архитектура (уже работает)

### Универсальная система

```
CalculationScreen (универсальный)
 └─ CalculatorRunnerScreen (универсальный)
     └─ CalculatorRunnerWM (универсальный)
         └─ Calculator (любой, реализующий интерфейс)
```

**Ключевой момент:** 
- ❌ **НЕ нужно** создавать отдельные экраны для каждого расчёта
- ❌ **НЕ нужно** создавать `CalculatorConfig`
- ✅ **Достаточно** создать `Calculator` и зарегистрировать его

---

## 📋 Процесс восстановления (упрощённый)

### Шаг 1: Создать Calculator (если его нет)

**Файл:** `lib/core/calculators/{category}/{name}_calculator.dart`

```dart
class MyCalculator implements Calculator {
  static const _field1 = FieldId('field1');
  static const _field2 = FieldId('field2');

  @override
  CalculatorSchema get schema => CalculatorSchema(
    title: 'Мой калькулятор',
    fields: [
      Field(
        id: _field1,
        label: 'Поле 1',
        quantity: Quantity.length,
        defaultUnit: LengthUnits.meter,
        validators: [Validators.positive()],
      ),
      // ...
    ],
  );

  @override
  List<CalculationResult> calculate(Map<FieldId, UnitValue> input) {
    // Формула
    final result = ...;
    return [
      CalculationResult(
        label: 'Результат',
        value: UnitValue(result, SomeUnits.unit),
      ),
    ];
  }
}
```

---

### Шаг 2: Зарегистрировать в CalculatorRegistry

**Файл:** `lib/core/calculators/calculator_registry.dart`

```dart
static final List<CalculatorDescriptor> all = [
  // ... существующие ...
  
  CalculatorDescriptor(
    id: 'my_calculator',
    title: 'Мой калькулятор',
    category: CalculatorCategory.construction,
    calculator: MyCalculator(),
  ),
];
```

---

### Шаг 3: Связать с CalculationSubcategory

**Файл:** `lib/features/calculations/domain/entities/calculation_subcategory.dart`

```dart
static const Map<CalculationSubcategory, String> _calculatorIdMap = {
  // ... существующие ...
  
  CalculationSubcategory.myCalculation: 'my_calculator',
};
```

---

### Шаг 4: Готово! ✅

**Больше ничего делать не нужно!**

- ✅ `CalculationScreen` автоматически использует `CalculatorRunnerScreen`
- ✅ `CalculatorRunnerScreen` автоматически использует `Calculator.schema`
- ✅ Поля ввода появляются автоматически
- ✅ Кнопка "Рассчитать" работает автоматически
- ✅ Результаты отображаются автоматически

---

## 🔍 Проверка текущего состояния

### ✅ Уже работают (автоматически):

1. **Electrical** (`electrical`)
   - ✅ Calculator создан
   - ✅ Зарегистрирован
   - ✅ Связан с `electricalCalculations`
   - ✅ UI работает автоматически

2. **HVAC Air Flow** (`hvac_air_flow`)
   - ✅ Calculator создан
   - ✅ Зарегистрирован
   - ✅ Связан с `hvacAirFlow`
   - ✅ UI работает автоматически

3. **HVAC Fan Selection** (`hvac_fan_selection`)
   - ✅ Calculator создан
   - ✅ Зарегистрирован
   - ✅ Связан с `hvacExhaustFanByFixtures`, `hvacExhaustFanByRoomSize`, `hvacWholeHouseFan`
   - ✅ UI работает автоматически

---

### ❌ Не работают (нет Calculator):

**Все остальные подкатегории** (31 шт.)

**Причина:** Нет `Calculator` в `core-calculators/`

**Решение:** Создать `Calculator` → Зарегистрировать → Связать

---

## 🎯 Массовое восстановление (план)

### Приоритет 1: HVAC (2 расчёта)

1. **Вентиляция чердака** (`hvacAtticVentilation`)
   - ❌ Нет Calculator
   - ⏳ Создать `AtticVentilationCalculator`

2. **Оценщик отопления** (`hvacHeatingEstimator`)
   - ❌ Нет Calculator
   - ⏳ Создать `HeatingEstimatorCalculator`

---

### Приоритет 2: Construction (12 расчётов)

**Примеры:**
- Площадь прямоугольника
- Площадь треугольника
- Объем параллелепипеда
- и т.д.

**План:** Создать по одному `Calculator` для каждого расчёта

---

### Приоритет 3: Converters (15 расчётов)

**Примеры:**
- Давление воздуха
- Температура
- Длина
- и т.д.

**План:** Создать по одному `Calculator` для каждого конвертера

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
      Field(
        id: _field2,
        label: 'Поле 2',
        quantity: Quantity.area,
        defaultUnit: AreaUnits.squareMeter,
        required: true,
        validators: [
          Validators.positive(),
        ],
      ),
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
- [ ] Зарегистрирован в `CalculatorRegistry.all`
- [ ] Добавлен в `_calculatorIdMap` в `CalculationSubcategory`
- [ ] Проверено, что `subcategory.calculator != null`
- [ ] Ручной тест: ввод → расчёт → результат

---

## 🚨 Важно: НЕ нужно создавать

- ❌ Отдельные экраны (`*_screen.dart`)
- ❌ Отдельные WM (`*_wm.dart`)
- ❌ `CalculatorConfig` классы
- ❌ Отдельные routes

**Всё это уже работает универсально!**

---

## 📊 Статус восстановления

| Категория | Всего | Реализовано | Осталось |
|-----------|-------|-------------|----------|
| Electrical | 1 | 1 (100%) | 0 |
| HVAC | 6 | 3 (50%) | 3 |
| Phone Measurements | 6 | 0 (0%) | 6 |
| Converters | 15 | 0 (0%) | 15 |
| Construction | 12 | 0 (0%) | 12 |
| **ИТОГО** | **40** | **4 (10%)** | **36** |

---

## 🎯 Следующие шаги

1. ✅ Electrical — эталон (готов)
2. ⏳ HVAC — добавить 3 калькулятора
3. ⏳ Construction — добавить 12 калькуляторов
4. ⏳ Converters — добавить 15 калькуляторов
5. ⏳ Phone Measurements — добавить 6 калькуляторов

**Формула успеха:** Создать `Calculator` → Зарегистрировать → Связать → Готово!
