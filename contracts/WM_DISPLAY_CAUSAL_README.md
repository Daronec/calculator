# WM ↔ Display Causal Contract

Критический контракт, гарантирующий причинно-следственную связь между WM и Display.

## Принцип

> **CALCULATE success → ровно один updateMainResult**
> **CALCULATE failure → ровно один showError**
> **Derived → только secondary, никогда main**

## Цель контракта

Гарантировать, что:

- ❌ Main результат не может обновляться дважды
- ❌ Derived не могут попасть в main
- ❌ Ошибка не может не очистить derived
- ❌ WM не может рендерить UI напрямую
- ✅ Каждый расчет обновляет main ровно один раз
- ✅ Derived всегда идут в secondary
- ✅ Ошибка всегда очищает derived

## Правила контракта

### CALCULATE_SUCCESS_UPDATES_MAIN_ONCE
Успешный расчет (CALCULATE effect с SUCCESS результатом) должен обновлять главный результат ровно один раз через updateMainResult(). Не 0, не 2, а ровно 1.

### CALCULATE_FAILURE_SHOWS_ERROR_ONCE
Неуспешный расчет (CALCULATE effect с FAILURE результатом) должен показывать ошибку ровно один раз через showError(). Не 0, не 2, а ровно 1.

### DERIVED_ONLY_SECONDARY
Derived значения должны обновляться ТОЛЬКО через updateSecondaryValues(). Они НИКОГДА не должны попадать в main result через updateMainResult().

### ERROR_CLEARS_DERIVED
При показе ошибки (showError) должны очищаться secondary значения через clearSecondaryValues().

### NO_MULTIPLE_MAIN_UPDATES
Главный результат не должен обновляться несколько раз за один расчет. Один расчет = одно обновление main result.

## Архитектура

```
WM Layer
  ↓ (эмитит Effect.CALCULATE)
Execution Layer
  ↓ (вызывает engine.calculate())
Engine
  ↓ (возвращает CalculationResult)
Display Service
  ↓ (обновляет UI через контроллеры)
UI
```

### WM Layer
- Эмитит Effect'ы
- НЕ рендерит UI
- НЕ форматирует строки

### Display Service
- Единственное место обновления UI
- updateMainResult() — только для main result
- updateSecondaryValues() — только для derived
- showError() — только для ошибок

### UI
- Отображает данные из Display Service
- Не знает о WM или Engine

## Тестирование

### DisplaySpy
Используется для проверки количества вызовов display методов:

```dart
final display = DisplaySpy();
// ... выполнение действий ...
expect(display.mainUpdates, 1);
expect(display.errorUpdates, 0);
```

### Контрактные тесты
- `test/contract/wm_display_causal_test.dart` — проверка контрактных правил

## Guard Scripts

`guards/wm_display_guard.sh` автоматически проверяет:

- Запрет прямого рендеринга UI в WM слое
- Запрет прямых вызовов display методов вне DisplayService

## Защита от нарушений

| Класс бага                  | Что было раньше            | Что теперь   |
| --------------------------- | -------------------------- | ------------ |
| Main прыгает                | update в нескольких местах | exactly once |
| Derived подменяют результат | путаница unit              | запрещено    |
| Ошибка не чистит UI         | stale derived              | обязано      |
| LLM «починил UI»            | сломал логику              | guard        |

## Полная причинная цепь

```
Intent.EQUALS
  → Effect.CALCULATE
    → Engine.calculate()
      → CalculationResult
        → exactly one Display update
          → updateMainResult() (success)
          → showError() (failure)
```

## Использование

### Проверка контракта локально

```bash
# Генерация guard
dart tools/generate_wm_display_guard.dart

# Запуск guard
bash guards/wm_display_guard.sh

# Запуск контрактных тестов
flutter test test/contract/wm_display_causal_test.dart
```

## CI/CD

GitHub Actions автоматически проверяет контракт при каждом PR.

## См. также

- `contracts/wm_display_causal.yaml` — полный контракт
- `ENGINE_RULES.md` — правила Engine
- `contracts/WM_CONTRACT_README.md` — контракт WM
- `contracts/WM_ENGINE_CAUSAL_README.md` — контракт WM ↔ Engine

