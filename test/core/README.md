# Тесты для Core платформы

## Структура тестов

```
test/core/
 ├─ units/
 │   └─ unit_value_test.dart
 ├─ calculators/
 │   └─ hvac/
 │       └─ air_flow_calculator_test.dart
 ├─ hvac/
 │   ├─ duct_network_test.dart
 │   ├─ system_curve_test.dart
 │   ├─ working_point_solver_test.dart
 │   └─ equipment/
 │       └─ fan_selector_test.dart
└─ project/
    └─ calculation_snapshot_test.dart
```

## Целевое покрытие

| Компонент | Целевое покрытие |
|-----------|------------------|
| `core/units` | 95-100% |
| `core/calculators` | 90-100% |
| `core/hvac` | 90%+ |
| `core/project` | 80-90% |

## Запуск тестов

### Все тесты core
```bash
flutter test test/core
```

### Конкретный файл
```bash
flutter test test/core/units/unit_value_test.dart
```

### С coverage
```bash
flutter test --coverage test/core
```

## Правила

- ✅ Тестируем инженерную математику
- ✅ Тестируем контракты калькуляторов
- ✅ Тестируем edge cases
- ❌ Не тестируем UI
- ❌ Не тестируем PDF layout

## Добавление новых тестов

При добавлении нового калькулятора **обязательно** создать тест:

```dart
test('new calculator calculates correctly', () {
  final calc = NewCalculator();
  final result = calc.calculate({...});
  expect(result.first.value.inBase, expectedValue);
});
```

