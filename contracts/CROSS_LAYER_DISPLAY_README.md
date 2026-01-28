# Cross-Layer Causal Contract

Критический контракт, гарантирующий что отображаемое значение = результат Engine без искажений.

## Принцип

> **То, что увидел пользователь = то, что посчитал Engine**
> 
> Без искажений, форматных багов, unit-ошибок и "магии UI".

## Цель контракта

Гарантировать, что:

- ❌ Главный результат не может быть изменен после Engine
- ❌ Никакая логика не может изменить числовой смысл результата
- ❌ Нельзя "поправить UI" или "чуть округлить в WM"
- ✅ Единственное допустимое преобразование: unit conversion + formatting
- ✅ DisplayedValue = format(UnitConversion.fromSI(EngineResult.valueSI, State.resultUnit))

## Формальная формула (канон)

```
DisplayedValue = format(
  UnitConversion.fromSI(
    EngineResult.valueSI,
    State.resultUnit
  )
)
```

**Никаких других путей.**

## Правила контракта

### DISPLAYED_VALUE_EQUALS_ENGINE_OUTPUT
Главный результат на экране является прямым отображением результата Engine. Единственные допустимые преобразования:
- unit conversion (SI → displayUnit)
- formatting (округление, строка)

### NO_ADDITIONAL_MATH_IN_WM_OR_UI
WM и UI НЕ должны изменять числовое значение результата, кроме unit conversion и formatting. Запрещена любая арифметика после Engine.

### DISPLAY_UNIT_DEFINED_BY_STATE
Единица отображения должна браться ТОЛЬКО из CalculatorState.resultUnit. Никакие другие источники единиц не допускаются.

### NO_RECOMPUTATION_OF_RESULT
Результат Engine НЕ должен пересчитываться в WM или UI. Используется ТОЛЬКО значение из CalculationResult.valueSI.

### FORMATTING_ONLY_AFTER_CONVERSION
Форматирование должно применяться ТОЛЬКО после unit conversion. Нельзя форматировать SI значение напрямую.

## Архитектура

```
Engine
  ↓ (возвращает CalculationResult.valueSI в SI)
UnitConversionService.fromSI()
  ↓ (конвертирует SI → displayUnit)
Formatting
  ↓ (форматирует для отображения)
Display Service
  ↓ (обновляет UI)
UI
```

### Порядок операций (обязательный)

1. **Engine** возвращает valueSI в SI единицах
2. **UnitConversion** конвертирует SI → displayUnit
3. **Formatting** форматирует для отображения
4. **Display Service** обновляет UI

**Нельзя изменить порядок или пропустить шаги.**

## Тестирование

### ResultTrace
Используется для проверки причинно-следственной связи:

```dart
final trace = ResultTrace.fromEngineResult(
  engineValueSI: 100.0,
  displayedValue: 328.084,
  displayedUnit: 'foot',
);

expect(trace.matchesEngineOutput(expectedDisplayedValue: 328.084), isTrue);
```

### Контрактные тесты
- `test/contract/cross_layer_display_test.dart` — проверка контрактных правил

## Guard Scripts

`guards/cross_layer_guard.sh` автоматически проверяет:

- Запрет арифметики на результатах Engine в WM/UI
- Запрет пересчета результата Engine

## Защита от нарушений

| Опасность      | Что было раньше            | Что теперь   |
| -------------- | -------------------------- | ------------ |
| "Поправил UI"  | изменил числовой смысл     | запрещено    |
| "Чуть округлил"| исказил результат          | запрещено    |
| "Пофиксил unit"| неправильная конвертация   | запрещено    |
| LLM "улучшил"  | сломал смысл               | guard        |

## Полная причинная цепь системы

```
Intent.EQUALS
  → Effect.CALCULATE
    → Engine.calculate()
      → CalculationResult.valueSI (SI)
        → UnitConversion.fromSI()
          → format()
            → DisplayService.updateMainResult()
              → UI
```

Каждое звено защищено контрактом.

## Использование

### Проверка контракта локально

```bash
# Генерация guard
dart tools/generate_cross_layer_guard.dart

# Запуск guard
bash guards/cross_layer_guard.sh

# Запуск контрактных тестов
flutter test test/contract/cross_layer_display_test.dart
```

## CI/CD

GitHub Actions автоматически проверяет контракт при каждом PR.

## См. также

- `contracts/cross_layer_display.yaml` — полный контракт
- `ENGINE_RULES.md` — правила Engine
- `contracts/WM_CONTRACT_README.md` — контракт WM
- `contracts/WM_ENGINE_CAUSAL_README.md` — контракт WM ↔ Engine
- `contracts/WM_DISPLAY_CAUSAL_README.md` — контракт WM ↔ Display

