# WM ↔ Engine Causal Contract

Критический контракт, гарантирующий причинно-следственную связь между WM и Engine.

## Принцип

> **EQUALS intent → ровно один CALCULATE effect → ровно один вызов engine.calculate()**

И **ничего больше**.

## Цель контракта

Гарантировать, что:

- ❌ Engine не может быть вызван без EQUALS intent
- ❌ EQUALS не может вызвать 0 или 2 расчета
- ❌ Engine не может быть вызван напрямую из WM
- ✅ Причинность зафиксирована контрактом
- ✅ LLM превращен в исполнителя, не автора логики

## Правила контракта

### EQUALS_TRIGGERS_ONE_CALCULATION
Intent.EQUALS должен эмитить ровно один Effect.CALCULATE. Не 0, не 2, а ровно 1.

### NO_CALCULATION_WITHOUT_EQUALS
Любой Intent, кроме EQUALS, НЕ должен эмитить Effect.CALCULATE. Расчет может быть вызван ТОЛЬКО через EQUALS.

### CALCULATE_CALLS_ENGINE_ONCE
Effect.CALCULATE должен вызывать engine.calculate() ровно один раз. Не 0, не 2, а ровно 1.

### NO_DIRECT_ENGINE_CALL_FROM_WM
WM НЕ должен вызывать engine.calculate() напрямую. Все вызовы Engine должны идти через Execution Layer.

## Архитектура

```
WM Layer
  ↓ (эмитит Effect.CALCULATE)
Execution Layer (CalculationExecutor)
  ↓ (вызывает engine.calculate())
Engine
```

### WM Layer
- Принимает Intent'ы
- Эмитит Effect'ы
- НЕ вызывает engine напрямую

### Execution Layer
- Единственное место вызова engine.calculate()
- Обрабатывает Effect.CALCULATE
- Выполняет расчет через CalculationExecutor

### Engine
- Выполняет расчеты
- Не знает о WM или Intent'ах

## Тестирование

### EngineSpy
Используется для проверки количества вызовов engine.calculate():

```dart
final engine = EngineSpy();
// ... выполнение действий ...
expect(engine.calculateCalls, 1);
```

### Контрактные тесты
- `test/contract/wm_engine_causal_test.dart` — проверка контрактных правил
- `test/golden/wm_equals_flow_test.dart` — поведенческие сценарии

## Guard Scripts

`guards/wm_engine_guard.sh` автоматически проверяет:

- Запрет прямых вызовов `engine.calculate()` в WM слое
- Запрет `calculate()` вне Execution Layer

## Защита от нарушений

| Опасность      | Что ломается                | Как контракт ловит |
| -------------- | --------------------------- | ------------------ |
| LLM «упростил» | двойной расчёт              | count ≠ 1          |
| Async баг      | calculate вызывается дважды | spy                |
| UI shortcut    | расчёт без equals           | guard              |
| Рефакторинг    | потерян calculate           | test               |

## Использование

### Проверка контракта локально

```bash
# Генерация guard
dart tools/generate_wm_engine_guard.dart

# Запуск guard
bash guards/wm_engine_guard.sh

# Запуск контрактных тестов
flutter test test/contract/wm_engine_causal_test.dart
flutter test test/golden/wm_equals_flow_test.dart
```

## CI/CD

GitHub Actions автоматически проверяет контракт при каждом PR.

## См. также

- `contracts/wm_engine_causal.yaml` — полный контракт
- `ENGINE_RULES.md` — правила Engine
- `contracts/WM_CONTRACT_README.md` — контракт WM
- `lib/features/calculator/domain/execution/calculation_executor.dart` — Execution Layer

