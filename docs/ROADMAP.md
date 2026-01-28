# 🗺️ Roadmap

## ✅ v1.0 — Core Calculator (COMPLETED)

**Цель:** базовый инженерный калькулятор с чистой архитектурой.

### Реализовано

* Arithmetic core
* Pipe calculations (volume, cutback)
* Unit conversion (SI-first)
* Clean separation:

  * UI
  * WM
  * Engine
* Manual testing guide
* Unit tests (formulas, conversion)
* Integration tests (UI → WM → Engine)

**Статус:** 🟢 Stable

---

## ✅ v1.1 — Hardening & Reliability (COMPLETED)

**Цель:** сделать систему устойчивой и предсказуемой.

### Реализовано

* Centralized validation (Engine)
* Явная модель ошибок (`CalculationResult.success / failure`)
* UI-safe error handling
* Защита от `NaN / Infinity`
* Debug logging (opt-in)
* Guard tests:

  * Engine never returns NaN
  * Error does not mutate state
  * UnitConversion round-trip invariant

**Статус:** 🟢 Production-ready core

---

## ✅ v1.2 — Hydraulics Pro (COMPLETED)

**Цель:** практическая инженерная гидравлика.

### Реализовано

* Reynolds-based flow regime detection
* Automatic friction factor:

  * Laminar: `64 / Re`
  * Turbulent: Swamee–Jain
* Unified hydraulics input
* Local losses (K-factor)
* Dynamic + Local pressure loss aggregation
* Derived parameters:

  * Re
  * flow regime
  * friction factor
  * dynamic / local losses
* Unit + integration tests

**Статус:** 🟢 Engineering-grade hydraulics

---

## ✅ v1.2.1 — UX Layer for Derived (COMPLETED)

**Цель:** объяснимость расчётов без UX-хаоса.

### Реализовано

* Чёткий DisplayService контракт
* Main Result ≠ Derived (архитектурный инвариант)
* Expandable "Details" panel
* Read-only derived values
* UX guard test (derived never becomes main)
* Устранена путаница `currentUnit / derived`

**Статус:** 🟢 UX-safe, explainable calculations

---

## ✅ v1.3 — Pipe & Fittings Catalog (COMPLETED)

**Цель:** убрать ручной ввод инженерных констант.

### Реализовано

* Pipe catalog:

  * material → roughness
  * nominal size → ID / OD
  * простой lookup-слой
* Fittings catalog:

  * elbows (90°, 45°)
  * tees (through, branch)
  * valves (ball, gate)
  * entrance / exit
* Автоматическое заполнение:

  * roughness из каталога
  * K-factors из каталога
* UI для выбора:

  * материал трубы
  * номинальный размер
  * фитинги (checkbox list)
* Интеграция с Hydraulics Pro:

  * WM автоматически подставляет данные из каталогов
  * Derived показывает информацию о трубе и фитингах

**Статус:** 🟢 Production-ready

---

## 🟡 v1.4 — Reporting & Export

**Цель:** использовать калькулятор как инженерный инструмент, а не только UI.

### Планируется

* Export:

  * PDF
  * CSV
* Report structure:

  * input parameters
  * main result
  * derived explanation
* Paperless tape → report source

**Статус:** 🟡 Planned

---

## 🔵 v2.0 — UX & Product Layer (FUTURE)

**Цель:** улучшение UX без риска для логики.

### Планируется

* Redesign calculator screen
* Explicit Mode selector (Basic / Pipe / Hydraulics)
* Derived visualization (graphs, breakdowns)
* Presets / templates

**Важно**

> v2.0 **не трогает Engine**, только presentation.

**Статус:** 🔵 Future

---

## 🧠 Архитектурные принципы (зафиксированы)

* SI-first calculations
* Engine is the single source of truth
* UI contains no business logic
* Derived values are explanations, not inputs
* Errors are explicit and safe
* Bugs are prevented by naming and contracts

---

## 🏁 Итоговое состояние проекта

На текущий момент проект:

* 🟢 архитектурно стабилен
* 🟢 защищён guard-тестами
* 🟢 готов к масштабированию
* 🟢 выглядит как **senior-level engineering work**

---

### Что логично делать дальше (рекомендация)

**Следующий шаг №1:**
➡️ `v1.3 — Pipe & Fittings Catalog`

Это:

* максимальная польза
* минимум архитектурного риска
* идеальное продолжение Hydraulics Pro
