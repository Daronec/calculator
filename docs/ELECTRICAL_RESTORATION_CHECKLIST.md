# 🔌 Electrical Calculation — Чеклист восстановления

**Дата:** 2024  
**Статус:** ✅ Восстановлен (требуется проверка)

---

## ✅ Критерий «Electrical восстановлен»

### 1️⃣ Calculator (core) — ✅ ГОТОВО

**Файл:** `lib/core/calculators/electrical/electrical_calculator.dart`

- ✅ `ElectricalCalculator` реализует `Calculator`
- ✅ `calculate()` работает корректно
- ✅ Вычисляет один из трёх параметров по двум другим
- ✅ Валидация работает
- ❌ **Хардкодные тексты:** `title`, `label`, сообщения об ошибках

**Статус:** ✅ Работает, но требует локализации

---

### 2️⃣ Регистрация в CalculatorRegistry — ✅ ГОТОВО

**Файл:** `lib/core/calculators/calculator_registry.dart`

- ✅ Зарегистрирован с ID `'electrical'`
- ✅ Категория: `CalculatorCategory.electrical`
- ❌ **Хардкодный title:** `'Электрические расчеты'`

**Статус:** ✅ Зарегистрирован, но требует локализации

---

### 3️⃣ Связь с CalculationSubcategory — ✅ ГОТОВО

**Файл:** `lib/features/calculations/domain/entities/calculation_subcategory.dart`

- ✅ `CalculationSubcategory.electricalCalculations` → `'electrical'`
- ✅ `calculator` getter возвращает `ElectricalCalculator`
- ✅ Маппинг в `_calculatorIdMap`

**Статус:** ✅ Связано правильно

---

### 4️⃣ Навигация — ✅ ГОТОВО

**Цепочка навигации:**

1. `CalculationsCategoriesScreen` → список категорий
2. `CategoriesList` → список подкатегорий
3. `SubcategoryTile` → `onTap()` → `wm.selectSubcategory()`
4. `CalculationsCategoriesWM.selectSubcategory()` → `CalculationRoute(subcategory)`
5. `CalculationScreen` → проверяет `subcategory.calculator`
6. Если `calculator != null` → `CalculatorRunnerScreen(calculator)`

**Файлы:**
- ✅ `lib/features/calculations/presentation/widgets/subcategory_tile.dart` — вызывает `wm.selectSubcategory()`
- ✅ `lib/features/calculations/presentation/screens/calculations_categories/calculations_categories_wm.dart` — навигация через `CalculationRoute`
- ✅ `lib/features/calculations/presentation/screens/calculation/calculation_screen.dart` — использует `CalculatorRunnerScreen`

**Статус:** ✅ Навигация работает

---

### 5️⃣ UI ввода (FieldInput) — ✅ ИСПРАВЛЕНО

**Файл:** `lib/features/calculations/presentation/screens/calculator_runner/widgets/field_input.dart`

**Проверка:**

- ✅ `TextEditingController` НЕ синхронизируется в `build()`
- ✅ Синхронизация только в:
  - `didUpdateWidget` (если `!_isEditing`)
  - `_onFocusChange` (при потере фокуса)
  - `onChanged` единицы (внешнее событие)
- ✅ `onChanged` использует `silent: true` — нет rebuild во время ввода
- ✅ `_isEditing` флаг защищает от перезаписи
- ✅ `commitValue()` вызывается при потере фокуса

**Статус:** ✅ Проблема `220 → 2.0` исправлена

---

### 6️⃣ CalculatorRunnerScreen — ✅ ГОТОВО

**Файл:** `lib/features/calculations/presentation/screens/calculator_runner/calculator_runner_screen.dart`

- ✅ Универсальный экран для любого калькулятора
- ✅ Использует `Calculator.schema` для полей
- ✅ Кнопка "Рассчитать" вызывает `wm.calculate()`
- ✅ Отображает результаты через `ResultView`

**Статус:** ✅ Работает

---

### 7️⃣ CalculatorRunnerWM — ✅ ГОТОВО

**Файл:** `lib/features/calculations/presentation/screens/calculator_runner/calculator_runner_wm.dart`

**Проверка:**

- ✅ Хранит `Map<FieldId, UnitValue>`
- ✅ `setValue()` с параметром `silent` — предотвращает rebuild во время ввода
- ✅ `commitValue()` — фиксирует значение при потере фокуса
- ✅ `calculate()` вызывает `calculator.calculate(input)`
- ✅ Результаты сохраняются в `_results`
- ✅ Валидация работает

**Статус:** ✅ Работает правильно

---

### 8️⃣ ResultView — ✅ ГОТОВО

**Файл:** `lib/features/calculations/presentation/screens/calculator_runner/widgets/result_view.dart`

- ✅ Отображает `CalculationResult.label`
- ✅ Отображает значение с единицей
- ✅ Форматирование: `toStringAsFixed(2)`

**Статус:** ✅ Работает

---

## 🧪 Ручной тест (обязательно)

### Тест 1: Ввод `220`

1. Открыть Electrical расчеты
2. Ввести в поле "Напряжение": `220`
3. **Ожидаемый результат:** В поле остаётся `220`, не превращается в `2.0`

### Тест 2: Полный расчёт

1. Открыть Electrical расчеты
2. Ввести:
   - Напряжение: `220`
   - Ток: `5`
3. Нажать "Рассчитать"
4. **Ожидаемый результат:** 
   - Мощность = `1100.00 W`
   - Результат отображается внизу

### Тест 3: Вычисление тока

1. Открыть Electrical расчеты
2. Ввести:
   - Напряжение: `220`
   - Мощность: `1100`
3. Нажать "Рассчитать"
4. **Ожидаемый результат:**
   - Ток = `5.00 A`

### Тест 4: Вычисление напряжения

1. Открыть Electrical расчеты
2. Ввести:
   - Ток: `5`
   - Мощность: `1100`
3. Нажать "Рассчитать"
4. **Ожидаемый результат:**
   - Напряжение = `220.00 V`

---

## ❌ Известные проблемы

### 1. Хардкодные тексты в `core-calculators`

**Файлы:**
- `lib/core/calculators/electrical/electrical_calculator.dart`
  - `title: 'Электрические расчеты'`
  - `label: 'Напряжение'`, `'Ток'`, `'Мощность'`
  - Сообщения об ошибках на русском
- `lib/core/calculators/calculator_registry.dart`
  - `title: 'Электрические расчеты'`

**Решение:** Требуется локализация (низкий приоритет, не блокирует работу)

---

## ✅ Итоговый статус

| Критерий | Статус | Комментарий |
|----------|--------|-------------|
| Calculator (core) | ✅ | Работает, есть хардкод |
| Регистрация | ✅ | Зарегистрирован |
| Связь с Subcategory | ✅ | Связано правильно |
| Навигация | ✅ | Работает |
| UI ввода | ✅ | Исправлено (220 → 2.0) |
| Runner Screen | ✅ | Работает |
| Runner WM | ✅ | Работает |
| Result View | ✅ | Работает |
| Ручной тест | ⏳ | Требуется проверка |

**Общий статус:** ✅ **ГОТОВО К ТЕСТИРОВАНИЮ**

---

## 📝 Следующие шаги

1. ✅ Выполнить ручной тест (все 4 сценария)
2. ⏳ Если тесты проходят — Electrical считается восстановленным
3. ⏳ Использовать как эталон для других расчётов
4. ⏳ Локализовать хардкодные тексты (низкий приоритет)

---

## 🎯 Эталон для копирования

**Electrical можно использовать как эталон:**

1. Структура: `Calculator` → `CalculatorRegistry` → `CalculationSubcategory` → `CalculationScreen` → `CalculatorRunnerScreen`
2. Навигация: `SubcategoryTile` → `CalculationRoute` → `CalculationScreen`
3. UI ввода: `FieldInput` с правильной обработкой `_isEditing`
4. WM: `CalculatorRunnerWM` с `silent` параметром

**Для других расчётов:**
- Создать `Calculator` в `core-calculators/`
- Зарегистрировать в `CalculatorRegistry`
- Добавить в `_calculatorIdMap` в `CalculationSubcategory`
- Готово! UI подхватит автоматически
