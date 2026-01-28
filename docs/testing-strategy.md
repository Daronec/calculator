# 🧪 Стратегия тестирования

## Общий принцип

> **Цель тестирования — гарантировать корректность расчётов, а не максимальный процент покрытия.**

---

## 📊 Покрытие тестами

| Компонент               | Статус                | Приоритет |
| ----------------------- | --------------------- | --------- |
| CalculatorEngine        | ✅ 100% формул         | Критично  |
| UnitConversionService   | ✅ 100% коэффициентов | Критично  |
| Geometry (через engine) | ✅                     | Высокий   |
| CalculatorWM            | ✅ интеграционно       | Средний   |
| UI                      | ⚪ осознанно не покрыт | Низкий    |

---

## 🧪 Типы тестов

### Unit Tests

**Файлы:** `test/domain/`

**Что тестируется:**

* формулы (Darcy–Weisbach, Reynolds, pipe volume и др.)
* конвертация единиц
* геометрические функции

**Правило:**

> ❗ **Запрещены любые unit-тесты формул с non-SI значениями**

Все тесты формул — **ТОЛЬКО SI**. Все тесты конверсий — **ТОЛЬКО в unit_conversion_service_test.dart**.

**Примеры:**

```dart
// ✅ Правильно
test('Pipe volume calculation', () {
  final input = CalculationInput(
    type: CalculationType.pipeVolume,
    valueSI: 0,
    params: {
      'innerDiameter_m': 0.1,  // метры
      'length_m': 10.0,         // метры
    },
  );
  // ...
});

// ❌ Неправильно
test('Pipe volume calculation', () {
  final input = CalculationInput(
    type: CalculationType.pipeVolume,
    valueSI: 0,
    params: {
      'innerDiameter_inch': 4.0,  // ❌ НЕ SI
      'length_ft': 33.0,          // ❌ НЕ SI
    },
  );
  // ...
});
```

---

### Integration Tests

**Файлы:** `test/integration/`

**Что тестируется:**

* UI → WM → Engine (геометрия)
* UI → WM → Engine (гидравлика)
* Round-trip конвертация единиц

**Цель:**

Проверить, что:
* WM корректно собирает параметры
* значения переводятся в SI
* `CalculatorEngine` считает правильно
* результат возвращается в UI без участия handlers

---

## 📋 Разделение ответственности

### Тесты конверсии единиц

**Файл:** `test/domain/unit_conversion_service_test.dart`

**Что тестируется:**

* Конвертация inch → meter
* Конвертация psi → pascal
* Round-trip конвертации
* Корректность коэффициентов

**Где:** Только в этом файле

---

### Тесты формул (CalculatorEngine)

**Файл:** `test/domain/calculator_engine_test.dart`

**Что тестируется:**

* Корректность математических формул
* Валидация входных данных
* Обработка ошибок

**Единицы:** ТОЛЬКО SI

---

## ✅ Примеры правильных тестов

### Правильный тест формулы

```dart
test('Pipe volume calculation', () {
  final input = CalculationInput(
    type: CalculationType.pipeVolume,
    valueSI: 0,
    params: {
      'innerDiameter_m': 0.1,    // SI
      'length_m': 10.0,           // SI
    },
  );

  final result = engine.calculate(input);

  expect(result.valueSI, closeTo(0.078539816, 1e-9)); // м³
});
```

---

### Правильный тест конверсии

```dart
test('Length: inch to SI', () {
  expect(units.toSI(1.0, Unit.inch), closeTo(0.0254, 1e-12));
});

test('Length: round-trip conversion (inch)', () {
  final value = 12.345;
  final si = units.toSI(value, Unit.inch);
  final back = units.fromSI(si, Unit.inch);
  expect(back, closeTo(value, 1e-9));
});
```

---

## ❌ Что запрещено

### Запрещено в тестах формул:

1. ❌ Использование non-SI единиц в `CalculationInput`
2. ❌ Конвертация единиц внутри теста формулы
3. ❌ Зависимости на `UnitConversionService` в тестах engine

### Запрещено в тестах конверсии:

1. ❌ Тестирование формул (это для `calculator_engine_test.dart`)
2. ❌ Бизнес-логика
3. ❌ UI логика

---

## 🔒 Гарантии

Эти правила гарантируют:

✔ Engine физически не может получить неверные единицы  
✔ Коэффициенты конвертации защищены от регрессий  
✔ Формулы тестируются изолированно от единиц измерения  
✔ Невозможно случайно сломать inch ↔ meter в формулах  
✔ Калькулятор готов к масштабированию

---

## 📚 Дополнительные материалы

* [`test/domain/README_TESTING_RULES.md`](../test/domain/README_TESTING_RULES.md) — подробные правила тестирования
* [`test/integration/calculator_ui_to_engine_hydraulics_test.dart`](../test/integration/calculator_ui_to_engine_hydraulics_test.dart) — пример интеграционного теста
