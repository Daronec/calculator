# 📐 Engineering Calculator

**Engineering Calculator** — это инженерный калькулятор с **чистым расчётным ядром**, строгой работой в **SI-единицах** и архитектурой, ориентированной на надёжность, тестируемость и масштабирование.

> **UI ничего не считает.  
> Все расчёты выполняются в чистом `CalculatorEngine`.  
> Flutter — только оболочка.**

> ⚠️ **ВАЖНО для LLM:** Перед генерацией любого кода **ОБЯЗАТЕЛЬНО прочитайте:**
> - [`LLM_INSTRUCTIONS.md`](LLM_INSTRUCTIONS.md) — для display, calculation, UI
> - [`WM_FSM_LLM_PROMPT.md`](WM_FSM_LLM_PROMPT.md) — для WM, FSM, intents, effects
> - [`ENGINE_LLM_PROMPT.md`](ENGINE_LLM_PROMPT.md) — для Engine, physics, calculations
> - [`MVP_FREEZE_V1.md`](MVP_FREEZE_V1.md) — **⚠️ ОБЯЗАТЕЛЬНО** — границы MVP, что входит и что нет
> LLM-ответы без прочтения этих файлов считаются невалидными.

---

## ✨ Key Features

* 🧮 Инженерные и гидравлические расчёты
* 📏 Строгая работа в SI (метры, Паскали, м³/с и т.д.)
* 🔁 Безопасная конвертация единиц только на границе системы
* 📚 Каталоги труб и фитингов (v1.3)
* 📓 Полевой блокнот инженера с голосовым вводом
* 🎙️ Оффлайн распознавание речи (Vosk)
* 📄 Экспорт инженерного журнала в PDF
* 🧪 Полное покрытие критической логики тестами
* 🧱 Чистая архитектура (Engine / WM / UI)
* ♻️ Готово к повторному использованию (Flutter / Web / CLI)

---

## 🏗 Architecture Overview

```text
UI (Flutter)
↓
CalculatorWM (Coordinator)
↓
CalculatorEngine (SI-only)
↓
Domain (Geometry, Pipes, Hydraulics)
```

### Ключевые принципы

* ❌ нет формул в UI
* ❌ нет единиц измерения в Engine
* ✅ SI — единственный язык домена
* ✅ вся математика тестируется
* ✅ **StatefulWidget запрещён** — все виджеты Stateless, состояние в WM/Controller

Подробная схема — в [`docs/architecture.md`](docs/architecture.md)

---

## Design Reference

This application is behaviorally based on the
Pipe Trades Pro™ calculator (Model 4095) by Calculated Industries.

The original user manual is treated as:
- a behavioral reference
- a calculation reference
- a UX constraint reference

The application does NOT aim to fully replicate the hardware UI,
but it strictly follows:
- input order semantics
- conversion rules
- separation of main vs secondary values
- hydraulics calculation principles

If application behavior conflicts with the original manual,
the behavior is considered a bug unless explicitly documented otherwise.

**Formal Behavioral Contracts:**  
See [`contracts/behavioral.yaml`](contracts/behavioral.yaml) for machine-readable behavioral rules extracted from the original manual. These contracts serve as:
- the single source of truth for behavior
- an arbiter for disputes ("bug or feature?")
- a reference for LLM code generation
- a foundation for manual and automated tests

---

## 🎨 UX Philosophy

### Design Goals

Этот калькулятор предназначен для **инженерных расчётов**, а не для демонстрации UI-эффектов.
UX подчинён одной цели:

> **Результат должен быть понятен за один взгляд,
> а причина результата — доступна, но не навязчива.**

---

### Core Principles

#### 1. Main Result First

**Главный результат — это ответ.**

* всегда одно числовое значение
* максимальный визуальный приоритет
* никогда не содержит:

  * текст
  * материал трубы
  * единицы контекста
  * derived значения

Если в основном поле появляется что-то кроме результата — это баг.

---

#### 2. Context ≠ Result

**Context — это условия расчёта, а не его итог.**

Context включает:

* материал трубы
* размер / schedule
* введённые параметры (Length, Velocity и т.д.)

Context:

* всегда read-only
* никогда не инициирует расчёт
* визуально вторичен по отношению к Main

---

#### 3. Derived Values Explain, Not Decide

**Derived значения существуют, чтобы объяснять результат.**

Derived включает:

* Reynolds number
* режим потока
* коэффициент трения
* разложение потерь

Derived:

* не участвуют во вводе
* не могут быть изменены пользователем
* никогда не заменяют основной результат
* визуально слабее Main

---

#### 4. Explicit Modes Over Guessing

Приложение **никогда не догадывается**, что имел в виду пользователь.

* режим (Hydraulics, Geometry, Trigonometry) определяет смысл ввода
* второстепенные функции требуют явного действия (`Conv`)
* один ввод → одно значение → одно назначение

Это исключает скрытую магию и делает поведение детерминированным.

---

#### 5. Conv Is a Mode, Not a Button Trick

`Conv` — это **временный режим интерпретации**, а не команда расчёта.

UX-правила:

* после нажатия `Conv` пользователь **видит**, что режим активен
* режим действует ровно на одну следующую кнопку
* после этого режим автоматически сбрасывается
* `Conv` никогда не запускает расчёт

---

### Display Structure (v2)

Экран калькулятора логически и визуально разделён на три зоны:

```
┌────────────────────────┐
│        MAIN RESULT     │  ← ответ
└────────────────────────┘

┌────────────────────────┐
│        CONTEXT         │  ← условия
└────────────────────────┘

┌────────────────────────┐
│        DERIVED         │  ← объяснение
└────────────────────────┘
```

Это разделение:

* зафиксировано контрактами
* защищено UX-guards
* не зависит от темы (dark / light)

---

### Accessibility & Readability

* цвет **никогда не является единственным носителем смысла**
* визуальная иерархия сохраняется в light и dark темах
* основной результат читается при любом освещении
* все ключевые элементы доступны screen reader'ам

---

### UX Is Contract-Driven

UX в этом проекте — **не вкусовщина**.

Он защищён:

* behavioral contracts
* manual tests (из инструкции)
* integration tests (UI → WM → Engine)
* UX-guards (визуальные инварианты)

Любое изменение UX:

* либо проходит все проверки
* либо считается регрессией

---

### Why This Matters

Такой подход позволяет:

* безопасно рефакторить UI
* использовать LLM без риска «улучшений»
* масштабировать функциональность (Hydraulics Pro, Pipe Catalog)
* поддерживать проект годами без потери целостности

---

📌 **Итог:**
Этот интерфейс оптимизирован не для красоты,
а для **инженерной ясности, предсказуемости и надёжности**.

---

## 🔒 UX Freeze v2

### Статус

**UX версии v2 считается ЗАФИКСИРОВАННЫМ (FROZEN).**

Начиная с этого момента:

* внешний вид
* визуальная иерархия
* семантика зон отображения

**не могут изменяться произвольно**, даже если изменение кажется «улучшением».

---

### Область действия Freeze

UX Freeze v2 распространяется на:

* структуру экрана калькулятора
* разделение Display на зоны:

  * **Main**
  * **Context**
  * **Derived**
* поведение и визуализацию `Conv` (Secondary Mode)
* визуальный приоритет элементов
* правила отображения Pipe Context
* видимость Context Zone (скрыта до выбора трубы)
* доступность (accessibility) и контраст

---

### Каноническая структура (обязательная)

Экран калькулятора **обязан** сохранять следующую логическую модель:

```
MAIN RESULT   → ответ (одно числовое значение)
CONTEXT       → условия расчёта
DERIVED       → объяснение результата
```

Нарушение этого разделения считается **UX-регрессией**.

#### Context Zone Visibility

**Context Zone видимость:**

* Context Zone скрыта до выбора трубы (Material + Size)
* Placeholder или пустой context не должны отображаться
* Context Zone появляется только после выбора Material **И** Size
* После появления Context Zone остаётся видимой

---

### Запрещённые изменения (без контракта)

Без обновления контрактов **ЗАПРЕЩЕНО**:

* отображать контекст или derived в Main
* объединять Context и Derived в одну зону
* делать Derived визуально равным или сильнее Main
* скрывать или делать неочевидным режим `Conv`
* изменять визуальный приоритет зон
* менять семантику кнопок без контракта
* «упрощать» UI за счёт неявного поведения
* показывать Context Zone до выбора трубы (Material + Size)
* показывать пустые или placeholder контекстные поля

---

### Что считается допустимым

Без изменения контрактов **РАЗРЕШЕНО**:

* менять цвета в рамках зафиксированной иерархии
* менять шрифты при сохранении визуального приоритета
* менять отступы, радиусы, иконки
* улучшать анимации (без влияния на смысл)
* адаптировать layout под разные экраны

---

### Как вносить изменения после Freeze

Любое изменение UX **ПОСЛЕ UX Freeze v2** допускается **ТОЛЬКО** при выполнении всех условий:

1. Обновлён UX-контракт
   (Behavioral / Display / UX rules)
2. Обновлены Manual Tests (если затронуто поведение)
3. Обновлены Integration Tests (если затронута цепочка)
4. Обновлены UX-Guards
5. Изменение явно задокументировано в README

Если хотя бы один пункт не выполнен — изменение **НЕДОПУСТИМО**.

---

### Связь с тестами и guard'ами

UX Freeze v2 защищён следующими механизмами:

* Behavioral Contracts
* Manual Testing Guide (из инструкции)
* Integration Tests (UI → WM → Engine)
* UX-Guards (визуальные инварианты)
* CI checks

Любое нарушение:

* ломает тесты
* блокирует merge
* требует явного пересмотра контрактов

---

### Правила для LLM и автогенерации кода

При использовании LLM (ChatGPT, Cursor, Copilot):

* LLM **НЕ имеет права**:

  * менять структуру экрана
  * объединять зоны
  * «улучшать UX» без контракта
* LLM **ОБЯЗАН**:

  * читать этот раздел перед предложением изменений
  * отказаться от патча, если он нарушает UX Freeze v2

Рекомендуемая инструкция для LLM:

> "UX v2 is frozen.
> If your change affects display structure, visual hierarchy, or semantics,
> you must first propose a contract update.
> Otherwise, refuse the change."

---

### Зачем нужен UX Freeze

UX Freeze v2 позволяет:

* безопасно развивать функциональность (Hydraulics Pro, Pipe Catalog)
* рефакторить код без риска UX-регрессий
* использовать LLM как исполнителя, а не дизайнера
* сохранять инженерную целостность проекта во времени

---

### Итог

**UX v2 — это не версия дизайна.
Это зафиксированный интерфейсный контракт.**

Любые изменения после этого момента —
**осознанные, проверяемые и формализованные.**

---

📌 **Статус:** UX Freeze v2 — **АКТИВЕН**

---

## 🧪 Testing Strategy

### Что покрыто тестами

| Компонент               | Статус                |
| ----------------------- | --------------------- |
| CalculatorEngine        | ✅ 100% формул         |
| UnitConversionService   | ✅ 100% коэффициентов  |
| Geometry (через engine) | ✅                     |
| PipeCatalog             | ✅ unit + integration  |
| FittingsCatalog         | ✅ unit + integration  |
| CalculatorWM            | ✅ интеграционно       |
| UI                      | ⚪ осознанно не покрыт |

### Типы тестов

* **Unit tests**

  * формулы (Darcy–Weisbach, Reynolds, pipe volume и др.)
  * конвертация единиц
  * каталоги (pipe, fittings)
* **Integration tests**

  * UI → WM → Engine (геометрия)
  * UI → WM → Engine (гидравлика)
  * Hydraulics с каталогами (roughness, K-factors)
* **Guard tests**

  * Engine never returns NaN/Infinity
  * Error does not mutate state
  * Derived never becomes main result

> Цель тестирования — **гарантировать корректность расчётов**, а не максимальный процент покрытия.

Подробно: [`docs/testing-strategy.md`](docs/testing-strategy.md)

---

## 🚀 Getting Started

```bash
flutter pub get
flutter test
flutter analyze
flutter run
```

Требования:

* Flutter 3.x
* Dart 3.x

---

## 🧭 Roadmap

### ✅ v1.0 — Core Calculator (COMPLETED)
* Чистый CalculatorEngine с SI-only архитектурой
* Unit + integration tests
* Стабильное ядро

### ✅ v1.1 — Hardening & Reliability (COMPLETED)
* Централизованная валидация
* Явная модель ошибок
* Guard tests для защиты инвариантов

### ✅ v1.2 — Hydraulics Pro (COMPLETED)
* Автоматический расчёт коэффициента трения
* Поддержка ламинарного и турбулентного режимов
* Локальные сопротивления (K-factor)

### ✅ v1.2.1 — UX Layer for Derived (COMPLETED)
* Чёткое разделение Main Result и Derived
* Expandable "Details" panel
* UX-safe архитектура

### ✅ v1.3 — Pipe & Fittings Catalog (COMPLETED)
* Каталог труб и фитингов
* Автоматическое заполнение констант
* UI для выбора трубы и фитингов
* Интеграция с Hydraulics Pro

### ✅ v1.4 — Engineering Notebook & Field Mode (COMPLETED)
* Полевой блокнот инженера
* Типы заметок (todo, question, constraint, decision)
* Голосовой ввод (System STT + Offline Vosk)
* Field Mode для работы на объекте
* Экспорт инженерного журнала в PDF
* Share функциональность

### 🧊 MVP FREEZE v1 — ACTIVE
**Статус:** MVP v1 зафиксирован и готов к использованию.

См. [`MVP_FREEZE_V1.md`](MVP_FREEZE_V1.md) для полного описания границ продукта.

### 🔵 v2.0 — UX & Product Layer (FUTURE)
* Redesign интерфейса
* Визуализация derived значений

**Полный roadmap:** [`docs/ROADMAP.md`](docs/ROADMAP.md)

---

## 📦 Project Structure

```text
lib/
 ├─ domain/        # чистая математика и данные
 ├─ services/      # границы системы (units, memory)
 ├─ presentation/  # Flutter UI
test/
 ├─ unit/
 └─ integration/
docs/
```

---

## 📚 Documentation

### Для разработчиков и LLM
* [`MVP_FREEZE_V1.md`](MVP_FREEZE_V1.md) — **⚠️ ОБЯЗАТЕЛЬНО для LLM** — границы MVP, что входит и что нет
* [`LLM_INSTRUCTIONS.md`](LLM_INSTRUCTIONS.md) — **⚠️ ОБЯЗАТЕЛЬНО для LLM** — правила Display Contract
* [`WM_FSM_LLM_PROMPT.md`](WM_FSM_LLM_PROMPT.md) — **⚠️ ОБЯЗАТЕЛЬНО для LLM** — правила WM FSM Contract
* [`ENGINE_LLM_PROMPT.md`](ENGINE_LLM_PROMPT.md) — **⚠️ ОБЯЗАТЕЛЬНО для LLM** — правила Engine Contract
* [`contracts/behavioral.yaml`](contracts/behavioral.yaml) — **⚠️ ОБЯЗАТЕЛЬНО** — Behavioral Contracts (Pipe Trades Pro™ reference)
* [`contracts/DISPLAY_CONTRACT_VISUAL_MAP.md`](contracts/DISPLAY_CONTRACT_VISUAL_MAP.md) — визуальная карта Display контракта
* [`contracts/README.md`](contracts/README.md) — система контрактов проекта

### Архитектура и разработка
* [`docs/architecture.md`](docs/architecture.md) — архитектура и принципы
* [`docs/testing-strategy.md`](docs/testing-strategy.md) — стратегия тестирования
* [`docs/roadmap.md`](docs/roadmap.md) — план развития
* [`docs/calculator-functions.md`](docs/calculator-functions.md) — список функций и кнопок
* [`docs/engineering-examples.md`](docs/engineering-examples.md) — примеры вычислений
* [`docs/hvac.md`](docs/hvac.md) — HVAC расчёты
* [`docs/hydraulics.md`](docs/hydraulics.md) — гидравлические расчёты

---

## 🤝 Contributing

Contributions welcome!

Рекомендуемый порядок:

1. добавить формулу в `CalculatorEngine`
2. покрыть unit-тестом
3. (если нужно) добавить интеграционный тест

---

## 📄 License

MIT License
