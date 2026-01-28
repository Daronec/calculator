# WM Contract System

Система контрактов для CalculatorWM — формальная защита Decision Layer от нарушений архитектуры.

## Принцип WM

> **WM = Decision Layer**
> 
> WM решает **что должно произойти**, но **не делает это сам**.

WM:
- принимает **Intent** (намерения пользователя)
- проверяет **контракт**
- эмитит **Effects** (эффекты)
- меняет **State** (состояние)

## Структура

```
contracts/
├── calculator_wm.yaml          # Контракт WM (источник истины)
└── WM_CONTRACT_README.md      # Этот файл

lib/features/calculator/presentation/screens/calculator/
├── intent.dart                 # Классы Intent
├── effect.dart                 # Классы Effect
└── wm_state.dart               # FSM модель состояний

tools/
└── generate_wm_guard.dart      # Генератор guard-скриптов из контракта

guards/
└── wm_guard.sh                 # Автоматически сгенерированный guard

test/contract/
└── wm_contract_test.dart      # Контрактные тесты для WM
```

## FSM Модель

### Состояния

- **IDLE** — калькулятор готов к вводу
- **EDITING** — пользователь вводит выражение
- **READY** — расчет выполнен, результат готов
- **CALCULATING** — расчет в процессе
- **ERROR** — произошла ошибка расчета

### Переходы

```
IDLE
 └─ DIGIT → EDITING
EDITING
 ├─ DIGIT → EDITING
 ├─ EQUALS → CALCULATING
 └─ CLEAR → IDLE
CALCULATING
 ├─ SUCCESS → READY
 └─ FAILURE → ERROR
READY
 ├─ DIGIT → EDITING
 ├─ CHANGE_* → EDITING
 └─ EQUALS → CALCULATING
ERROR
 ├─ CLEAR → IDLE
 └─ DIGIT → EDITING
```

## Правила контракта

### CALCULATION_ONLY_AFTER_EQUALS
CALCULATE effect должен эмитироваться только после EQUALS intent.

### NO_SIDE_EFFECTS_IN_WM
WM не должен выполнять IO, рендеринг или расчеты напрямую. WM только эмитит Effects.

### STATE_MUTATION_ONLY_IN_WM
Состояние может изменяться только внутри WM. Внешний код не должен мутировать состояние WM напрямую.

### NO_CALCULATION_WHEN_ERROR
EQUALS intent в состоянии ERROR не должен вызывать расчет. Ошибка должна быть очищена сначала (через CLEAR intent).

### ONE_CALCULATION_PER_EQUALS
Каждый EQUALS intent производит ровно один CALCULATE effect. Множественные EQUALS подряд не должны производить множественные расчеты.

### NO_DIRECT_ENGINE_CALLS
WM не должен вызывать `engine.calculate()` напрямую. Все расчеты должны идти через Effects.

### NO_DIRECT_DISPLAY_UPDATES
WM не должен обновлять display напрямую (например, `display.update()`). Обновления display должны идти через Effects.

### INTENT_FIRST_API
WM должен использовать Intent-first API. Все действия пользователя должны быть преобразованы в Intent'ы перед обработкой.

## Использование

### Обновление контракта

1. Отредактируйте `contracts/calculator_wm.yaml`
2. Перегенерируйте guard:
   ```bash
   dart tools/generate_wm_guard.dart
   ```
3. Реализуйте новые тесты в `test/contract/wm_contract_test.dart`

### Проверка контракта локально

```bash
# Генерация guard
dart tools/generate_wm_guard.dart

# Запуск guard
bash guards/wm_guard.sh

# Запуск контрактных тестов
flutter test test/contract/wm_contract_test.dart
```

## Intent-first API

### ❌ Запрещено

```dart
wm.onEqualsPressed();
wm.calculate();
wm.updateDisplay();
```

### ✅ Разрешено

```dart
wm.handle(Intent.equals());
wm.handle(Intent.digit('5'));
wm.handle(Intent.clear());
```

## Эмиссия Effects

WM **НЕ делает**:
- `engine.calculate()`
- `display.update()`
- `setState()`

WM **говорит**, что это нужно сделать через Effects:
- `Effect.calculate()`
- `Effect.updateDisplay()`
- `Effect.showError()`

## CI/CD

GitHub Actions автоматически проверяет контракт WM при каждом PR:
- Валидация контракта
- Генерация и запуск guards
- Запуск контрактных тестов

См. `.github/workflows/engine_contract.yml`

## Важные правила

1. **Не редактируйте сгенерированные файлы вручную**
   - `guards/wm_guard.sh` — генерируется автоматически

2. **Каждое правило контракта должно иметь тест**
   - Если правило без теста = нарушение контракта

3. **Изменения в WM требуют обновления контракта**
   - Нельзя "тихо" изменить поведение WM
   - Контракт должен быть обновлен первым

4. **LLM не может "улучшить" WM без изменения контракта**
   - Любое изменение требует:
     1. Обновления контракта
     2. Обновления тестов
     3. Только потом изменения кода

## Почему WM contracts особенно важны для LLM

LLM:
- любит вызывать `engine.calculate()` напрямую
- любит "упростить" логику
- не понимает, что такое Decision Layer

WM contracts:
- **запрещают** неправильные паттерны
- **навязывают** Intent → Effect модель
- делают LLM **исполнителем сценариев**, а не архитектором

## WM ↔ Engine Causal Contract

Критический контракт между WM и Engine гарантирует причинно-следственную связь:

- **EQUALS intent** → ровно один **CALCULATE effect** → ровно один вызов **engine.calculate()**

См. `contracts/wm_engine_causal.yaml` для полного описания.

### Правила

- `EQUALS_TRIGGERS_ONE_CALCULATION` — EQUALS эмитит ровно один CALCULATE
- `NO_CALCULATION_WITHOUT_EQUALS` — расчет только через EQUALS
- `CALCULATE_CALLS_ENGINE_ONCE` — CALCULATE вызывает engine ровно один раз
- `NO_DIRECT_ENGINE_CALL_FROM_WM` — WM не вызывает engine напрямую

### Execution Layer

Все вызовы `engine.calculate()` должны идти через `CalculationExecutor` в Execution Layer.

WM эмитит `Effect.CALCULATE`, Execution Layer выполняет его.

## WM ↔ Display Causal Contract

Критический контракт между WM и Display гарантирует причинно-следственную связь:

- **CALCULATE success** → ровно один **updateMainResult**
- **CALCULATE failure** → ровно один **showError**
- **Derived** → только secondary, никогда main
- **Error** → очищает derived

См. `contracts/wm_display_causal.yaml` для полного описания.

### Правила

- `CALCULATE_SUCCESS_UPDATES_MAIN_ONCE` — успешный расчет обновляет main ровно один раз
- `CALCULATE_FAILURE_SHOWS_ERROR_ONCE` — ошибка показывается ровно один раз
- `DERIVED_ONLY_SECONDARY` — derived только в secondary, никогда в main
- `ERROR_CLEARS_DERIVED` — ошибка очищает derived значения
- `NO_MULTIPLE_MAIN_UPDATES` — один расчет = одно обновление main

### Архитектура

WM эмитит Effects, Display Service обрабатывает их:
- `Effect.CALCULATE` → Execution Layer → Display Service
- Display Service обновляет UI через контроллеры

## См. также

- `contracts/calculator_wm.yaml` — полный контракт WM
- `contracts/wm_engine_causal.yaml` — контракт WM ↔ Engine
- `contracts/wm_display_causal.yaml` — контракт WM ↔ Display
- `ENGINE_RULES.md` — основные правила Engine
- `contracts/README.md` — документация системы контрактов Engine

