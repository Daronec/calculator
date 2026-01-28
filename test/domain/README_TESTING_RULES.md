# Правила тестирования калькулятора

## 🎯 Критическое правило

> ❗ **Запрещены любые unit-тесты формул с non-SI значениями**

### Все тесты формул — ТОЛЬКО SI

**Правильно:**
```dart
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
```

**Неправильно:**
```dart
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

## 📋 Разделение ответственности

### Тесты конверсии единиц

**Файл:** `test/domain/unit_conversion_service_test.dart`

**Что тестируется:**
- Конвертация inch → meter
- Конвертация psi → pascal
- Round-trip конвертации
- Корректность коэффициентов

**Где:** Только в этом файле

---

### Тесты формул (CalculatorEngine)

**Файл:** `test/domain/calculator_engine_test.dart`

**Что тестируется:**
- Корректность математических формул
- Валидация входных данных
- Обработка ошибок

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
