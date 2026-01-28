# Contract System — Полная система контрактов

Система контрактов для калькулятора — формальная защита архитектуры от нарушений.

## Принцип

> **Контракт → Guards → Tests → Code → CI**
> **НИКОГДА наоборот.**

## Структура контрактов

```
contracts/
├── behavioral.yaml                  # Behavioral Contracts (Pipe Trades Pro™ reference)
├── calculator_engine.yaml          # Контракт Engine
├── calculator_wm.yaml               # Контракт WM
├── wm_engine_causal.yaml            # Контракт WM ↔ Engine
├── wm_display_causal.yaml           # Контракт WM ↔ Display
├── cross_layer_display.yaml         # Контракт Cross-Layer
└── schema/
    └── engine_contract.schema.yaml  # Схема валидации
```

## Полная причинная цепь

```
Intent.EQUALS
  → WM FSM (Intent → Effect)
    → Effect.CALCULATE
      → Execution Layer
        → Engine.calculate() (SI, deterministic)
          → CalculationResult.valueSI
            → UnitConversion.fromSI()
              → format()
                → DisplayService.updateMainResult()
                  → UI
```

Каждое звено защищено контрактом.

## Контракты

### 0. Behavioral Contracts (External Reference)
**Файл:** `contracts/behavioral.yaml`

**Назначение:**
Формальные правила поведения, извлеченные из оригинального мануала Pipe Trades Pro™ (Model 4095).

**Инварианты:**
- Input order (numbers first)
- Conversion & secondary functions (Conv is mandatory)
- Mode-driven interpretation
- Calculation trigger (Equals only)
- Main vs secondary display separation
- Error handling
- Hydraulics calculation principles
- Determinism
- Visibility

**Использование:**
- Арбитр споров ("это баг или фича?")
- Единственный источник истины для LLM
- Основание для manual + automated tests
- Защита от "удобных" интерпретаций

**См. также:**
- `README.md` (Design Reference section)

### 1. Engine Contract
**Файл:** `contracts/calculator_engine.yaml`

**Инварианты:**
- Engine всегда возвращает CalculationResult
- Engine не возвращает NaN или Infinity
- Engine работает только с SI единицами
- Производные значения не влияют на расчет
- Engine детерминирован

**См. также:**
- `ENGINE_RULES.md`
- `contracts/README.md` (Engine)

### 2. WM Contract
**Файл:** `contracts/calculator_wm.yaml`

**Инварианты:**
- WM = Decision Layer (Intent → Effect)
- Расчет только после EQUALS intent
- Один EQUALS = один CALCULATE effect
- WM не выполняет побочные эффекты
- State мутируется только в WM

**См. также:**
- `contracts/WM_CONTRACT_README.md`

### 3. WM ↔ Engine Causal Contract
**Файл:** `contracts/wm_engine_causal.yaml`

**Инварианты:**
- EQUALS intent → ровно один CALCULATE effect → ровно один engine.calculate()
- Нет расчета без EQUALS
- Engine не вызывается напрямую из WM

**См. также:**
- `contracts/WM_ENGINE_CAUSAL_README.md`

### 4. WM ↔ Display Causal Contract
**Файл:** `contracts/wm_display_causal.yaml`

**Инварианты:**
- CALCULATE success → ровно один updateMainResult
- CALCULATE failure → ровно один showError
- Derived → только secondary, никогда main
- Error → очищает derived
- Pipe material → только secondary, никогда main

**См. также:**
- `contracts/WM_DISPLAY_CAUSAL_README.md`
- `contracts/DISPLAY_CONTRACT_VISUAL_MAP.md` — **визуальная карта Display контракта**

### 5. Cross-Layer Display Contract
**Файл:** `contracts/cross_layer_display.yaml`

**Инварианты:**
- DisplayedValue = format(UnitConversion.fromSI(EngineResult.valueSI, State.resultUnit))
- Нет арифметики в WM/UI после Engine
- Единица отображения только из State
- Нет пересчета результата Engine

**См. также:**
- `contracts/CROSS_LAYER_DISPLAY_README.md`

## Инструменты

### Генераторы
- `tools/generate_engine_guard.dart` — генератор guard для Engine
- `tools/generate_wm_guard.dart` — генератор guard для WM
- `tools/generate_wm_engine_guard.dart` — генератор guard для WM ↔ Engine
- `tools/generate_wm_display_guard.dart` — генератор guard для WM ↔ Display
- `tools/generate_cross_layer_guard.dart` — генератор guard для Cross-Layer
- `tools/generate_engine_contract_tests.dart` — генератор тест-скелетов

### Guards
- `guards/engine_guard.sh` — проверка Engine контракта
- `guards/wm_guard.sh` — проверка WM контракта
- `guards/wm_engine_guard.sh` — проверка WM ↔ Engine контракта
- `guards/wm_display_guard.sh` — проверка WM ↔ Display контракта
- `guards/display_guard.sh` — проверка Display контракта (запрет строковых значений в main)
- `guards/cross_layer_guard.sh` — проверка Cross-Layer контракта

### Spies (для тестирования)
- `test/spies/engine_spy.dart` — spy для Engine
- `test/spies/display_spy.dart` — spy для Display

### Tracing
- `test/tracing/result_trace.dart` — трассировка результата от Engine до Display

## Тесты

### Контрактные тесты
- `test/contract/engine_contract_test.dart` — базовые контрактные тесты Engine
- `test/contract/engine_causality_test.dart` — причинно-следственные тесты Engine
- `test/contract/wm_contract_test.dart` — контрактные тесты WM
- `test/contract/wm_engine_causal_test.dart` — тесты WM ↔ Engine
- `test/contract/wm_display_causal_test.dart` — тесты WM ↔ Display
- `test/contract/cross_layer_display_test.dart` — тесты Cross-Layer

### Golden Scenario Tests
- `test/golden/wm_equals_flow_test.dart` — поведенческие сценарии EQUALS flow

## Использование

### Обновление контракта

1. Отредактируйте соответствующий YAML файл в `contracts/`
2. Перегенерируйте guard:
   ```bash
   dart tools/generate_*_guard.dart
   ```
3. Реализуйте новые тесты в `test/contract/`

### Проверка всех контрактов локально

```bash
# Генерация всех guards
dart tools/generate_engine_guard.dart
dart tools/generate_wm_guard.dart
dart tools/generate_wm_engine_guard.dart
dart tools/generate_wm_display_guard.dart
dart tools/generate_cross_layer_guard.dart

# Запуск всех guards
bash guards/engine_guard.sh
bash guards/wm_guard.sh
bash guards/wm_engine_guard.sh
bash guards/wm_display_guard.sh
bash guards/cross_layer_guard.sh

# Запуск всех контрактных тестов
flutter test test/contract/
```

## CI/CD

GitHub Actions автоматически проверяет все контракты при каждом PR:

- Валидация контрактов
- Генерация и запуск guards
- Запуск контрактных тестов

См. `.github/workflows/engine_contract.yml`

## Важные правила

1. **Не редактируйте сгенерированные файлы вручную**
   - Все `guards/*.sh` — генерируются автоматически

2. **Каждое правило контракта должно иметь тест**
   - Если правило без теста = нарушение контракта

3. **Изменения требуют обновления контракта**
   - Нельзя "тихо" изменить поведение
   - Контракт должен быть обновлен первым

4. **LLM не может "улучшить" без изменения контракта**
   - Любое изменение требует:
     1. Обновления контракта
     2. Обновления тестов
     3. Только потом изменения кода

## Защита от нарушений

Система контрактов защищает от:

| Опасность      | Что ломается                | Как контракт ловит |
| -------------- | --------------------------- | ------------------ |
| LLM «упростил» | двойной расчёт              | count ≠ 1          |
| Async баг      | calculate вызывается дважды | spy                |
| UI shortcut    | расчёт без equals           | guard              |
| Рефакторинг    | потерян calculate           | test               |
| "Поправил UI"  | изменил числовой смысл     | guard              |
| "Чуть округлил"| исказил результат          | test               |

## Итог

Система имеет **полную причинную цепь** с формальной защитой:

- ✅ Engine защищен от случайных изменений
- ✅ WM защищен от архитектурных нарушений
- ✅ Причинно-следственные связи зафиксированы
- ✅ Display защищен от искажений
- ✅ Cross-layer инварианты гарантированы
- ✅ LLM превращен в исполнителя, не автора логики

Это **уровень production-grade systems engineering**.

## См. также

### LLM Prompts (обязательно для LLM)
- `LLM_INSTRUCTIONS.md` — **⚠️ ОБЯЗАТЕЛЬНО для LLM** — канонический промпт с правилами Display Contract
- `WM_FSM_LLM_PROMPT.md` — **⚠️ ОБЯЗАТЕЛЬНО для LLM** — канонический промпт с правилами WM FSM Contract
- `ENGINE_LLM_PROMPT.md` — **⚠️ ОБЯЗАТЕЛЬНО для LLM** — канонический промпт с правилами Engine Contract

### Контракты и документация
- `ENGINE_RULES.md` — основные правила Engine
- `contracts/WM_CONTRACT_README.md` — контракт WM
- `contracts/WM_ENGINE_CAUSAL_README.md` — контракт WM ↔ Engine
- `contracts/WM_DISPLAY_CAUSAL_README.md` — контракт WM ↔ Display
- `contracts/DISPLAY_CONTRACT_VISUAL_MAP.md` — **визуальная карта Display контракта** (для людей и LLM)
- `contracts/CROSS_LAYER_DISPLAY_README.md` — контракт Cross-Layer
