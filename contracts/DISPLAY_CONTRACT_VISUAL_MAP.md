# 🧠 DISPLAY CONTRACT — VISUAL MAP

## "What goes where, and why it can never break"

---

## 1️⃣ Общая картина (слои и поток)

```
┌────────────┐
│   ENGINE   │
│            │
│ valueSI    │  ← единственный числовой источник истины
│ derived{}  │
└─────┬──────┘
      │
      │ (SI only)
      ▼
┌────────────┐
│ UNIT       │
│ CONVERSION │
│            │
│ fromSI()   │
└─────┬──────┘
      │
      │ (numeric only)
      ▼
┌────────────┐
│ DISPLAY    │
│ SERVICE    │
│            │
│ ┌────────┐ │
│ │ MAIN   │ │  ← ТОЛЬКО числовой результат
│ └────────┘ │
│ ┌────────┐ │
│ │ SECOND │ │  ← Контекст / derived / объяснения
│ └────────┘ │
└────────────┘
```

---

## 2️⃣ MAIN DISPLAY — строгий контракт

```
┌─────────────────────────┐
│        MAIN VALUE       │
│                         │
│   12.37 bar             │
│                         │
└─────────────────────────┘
```

### ✅ Что МОЖЕТ быть в Main

- `Engine.valueSI` (после конвертации)
- Результат `UnitConversion.fromSI()`
- Форматирование (округление, строка для отображения)
- Числовые значения с единицами измерения

### ❌ Что НИКОГДА не может быть в Main

- ❌ Материал трубы (pipe material)
- ❌ Размер трубы (pipe size)
- ❌ Re, f, regime (derived значения)
- ❌ K-factor (derived значения)
- ❌ Текст, enum, label
- ❌ Derived / context значения
- ❌ "Удобные" UI значения
- ❌ Строковые значения (кроме ошибок)

📌 **Main = ответ. Не контекст.**

---

## 3️⃣ SECONDARY (DERIVED / CONTEXT) — разрешённая зона

```
┌─────────────────────────┐
│        DETAILS          │
│─────────────────────────│
│ Flow regime : turbulent │
│ Reynolds    : 145 000   │
│ Friction f  : 0.018     │
│ Local K Σ   : 1.20      │
│                         │
│ Pipe                    │
│  • Material : STEEL     │
│  • Size     : 2"        │
└─────────────────────────┘
```

### ✅ Что ДОЛЖНО быть здесь

- Derived значения (Re, f, regime, losses)
- Pipe material (материал трубы)
- Pipe size (размер трубы)
- Context выбора (контекстные данные)
- Объяснения результата
- K-factor суммы
- Геометрические параметры

📌 **Secondary = "почему так получилось"**

---

## 4️⃣ Каноническое разделение данных (таблица)

| Данные          | Источник        | Где отображаются | Метод DisplayService        |
| --------------- | --------------- | ---------------- | --------------------------- |
| valueSI         | Engine          | ❌ напрямую       | -                           |
| converted value | UnitConversion  | ✅ Main           | `updateMainResult()`        |
| unit            | State           | ✅ Main           | `updateMainResult()`        |
| error           | Engine          | ✅ Main (замена)  | `showError()`               |
| derived         | Engine          | ✅ Secondary      | `updateSecondaryValues()`   |
| pipe material   | Catalog / State | ✅ Secondary      | `updateSecondaryValues()`   |
| pipe size       | Catalog / State | ✅ Secondary      | `updateSecondaryValues()`   |
| labels / text   | UI              | ✅ Secondary      | `updateSecondaryValues()`   |

---

## 5️⃣ Запрещённые пути (жёстко)

### ❌ НЕЛЬЗЯ

```
PipeMaterial ───────▶ updateMainResult ❌
DerivedValue ───────▶ updateMainResult ❌
UI logic ───────────▶ arithmetic ❌
WM ────────────────▶ format numbers ❌
String value ───────▶ updateMainResult ❌
state.result.value = material ❌
setResult(material) ❌
```

### ✅ МОЖНО

```
Engine.valueSI ─▶ UnitConversion ─▶ updateMainResult ✅
Derived ─────────▶ updateSecondaryValues ✅
Context ─────────▶ updateSecondaryValues ✅
PipeMaterial ────▶ updateSecondaryValues ✅
```

---

## 6️⃣ DisplayService — канонический API

```dart
/// ✅ ТОЛЬКО ЧИСЛО
void updateMainResult({
  required double value,  // ТОЛЬКО числовое значение
  required String unit,   // Единица измерения
});

/// ✅ ВСЁ ОСТАЛЬНОЕ
void updateSecondaryValues(List<DerivedSection> sections);

/// ✅ ОШИБКА = ЗАМЕНА MAIN
void showError(String message);

/// ✅ ЧИСТКА
void clearSecondaryValues();
```

📌 Если метод не укладывается в эту карту — он лишний.

---

## 7️⃣ Контрактные инварианты (коротко, жёстко)

```text
INV-1: Main display shows exactly one numeric value
INV-2: Main display is projection of Engine output only
INV-3: Derived/context never appear in Main
INV-4: Error replaces Main and clears Secondary
INV-5: Secondary never affects calculation
INV-6: Pipe material never appears in Main
INV-7: String values never appear in Main (except errors)
```

---

## 8️⃣ Golden mental model (для людей и LLM)

> 🧠 **Если это "ответ" → Main**  
> 🧠 **Если это "почему" → Secondary**  
> 🧠 **Если это "выбор пользователя" → Secondary**  
> 🧠 **Если это "не число" → никогда Main**

### Примеры принятия решений

| Вопрос                    | Ответ                    | Где отображать |
| ------------------------- | ------------------------ | -------------- |
| "Какое давление?"         | `12.37 bar`              | ✅ Main         |
| "Из какого материала?"    | `STEEL`                  | ✅ Secondary    |
| "Какой размер трубы?"     | `2"`                     | ✅ Secondary    |
| "Какое число Рейнольдса?" | `145000` (derived)       | ✅ Secondary    |
| "Какая ошибка?"           | `"Pipe not found"`       | ✅ Main (error) |

---

## 9️⃣ Почему эта карта критична для LLM

LLM:

* не чувствует UX-семантику
* путает "важно" и "главное"
* любит "показать всё в одном месте"

Эта карта:

* убирает неоднозначность
* превращает Display в **чёткий протокол**
* позволяет писать guard'ы и тесты
* делает ошибки **невозможными, а не маловероятными**

---

## 🔟 Примеры правильного использования

### ✅ Правильно: Main = числовой результат

```dart
// Engine вернул valueSI = 100.0 (в метрах)
final displayValue = unitConversion.fromSI(100.0, Unit.bar);
displayService.updateMainResult(
  value: displayValue,  // 12.37
  unit: 'bar',
);
// Main показывает: "12.37 bar"
```

### ✅ Правильно: Secondary = контекст и derived

```dart
displayService.updateSecondaryValues([
  DerivedSection(
    title: 'Pipe',
    items: [
      DerivedItem(label: 'Material', value: 'STEEL'),
      DerivedItem(label: 'Size', value: '2"'),
    ],
  ),
  DerivedSection(
    title: 'Flow',
    items: [
      DerivedItem(label: 'Reynolds', value: '145000'),
      DerivedItem(label: 'Regime', value: 'turbulent'),
    ],
  ),
]);
```

### ❌ Неправильно: Материал в Main

```dart
// ❌ НИКОГДА ТАК НЕ ДЕЛАТЬ
displayService.updateMainResult(
  value: 0.0,  // фейковое значение
  unit: 'STEEL',  // ❌ это не единица измерения!
);

// ❌ НИКОГДА ТАК НЕ ДЕЛАТЬ
state.result.value = 'STEEL';  // ❌ строка в main result
```

---

## 1️⃣1️⃣ Guard проверки

Guard автоматически проверяет:

1. ✅ `updateMainResult` вызывается только с числовыми значениями
2. ✅ Материал трубы не устанавливается в `state.result.value`
3. ✅ `setResult` не вызывается с материалом
4. ✅ Строковые значения не попадают в main result

См. `guards/display_guard.sh` для деталей.

---

## 1️⃣2️⃣ Контрактные тесты

Тесты проверяют:

- `PIPE_MATERIAL_NEVER_MAIN` — материал никогда не попадает в main
- `DERIVED_ONLY_SECONDARY` — derived только в secondary
- `CALCULATE_SUCCESS_UPDATES_MAIN_ONCE` — один расчет = одно обновление main

См. `test/contract/wm_display_causal_test.dart` для деталей.

---

## 1️⃣3️⃣ Связь с другими контрактами

### WM ↔ Display Causal Contract

- `CALCULATE` effect → `updateMainResult()` (ровно 1 раз)
- `CALCULATE` failure → `showError()` (ровно 1 раз)
- Derived → `updateSecondaryValues()` (только)

### Cross-Layer Contract

- Main display value = projection of Engine output ONLY
- Secondary = context, derived, explanations

---

## 📚 См. также

- `contracts/wm_display_causal.yaml` — полный контракт
- `test/contract/wm_display_causal_test.dart` — контрактные тесты
- `guards/display_guard.sh` — автоматические проверки
- `ENGINE_RULES.md` — правила Engine

---

## 🎯 Быстрая справка

**Вопрос: "Куда положить X?"**

1. Это число из Engine? → Main
2. Это контекст/выбор? → Secondary
3. Это объяснение? → Secondary
4. Это ошибка? → Main (через `showError`)
5. Это строка? → Secondary (никогда Main)

**Если сомневаешься → Secondary.**

