# Ключевые правила архитектуры калькулятора

## 🎯 Основные принципы

### 1. CalculatorEngine — только SI

> **CalculatorEngine принимает и возвращает ТОЛЬКО SI единицы**

- ❌ Запрещено: inches, feet, psi, gpm, °F, lb в Engine
- ✅ Разрешено: метры, Паскали, кг, радианы
- Все расчеты внутри Engine выполняются в SI единицах
- Engine не знает о единицах измерения пользователя

**См. подробности:** `README_SI_CORE.md`

---

### 2. UnitConversion — только на границе

> **UnitConversionService используется ТОЛЬКО на границе UI/SI**

- Конвертация выполняется в `CalculatorWM`
- Engine не знает о единицах измерения
- Все расчеты внутри Engine в SI
- Конвертация: UI → SI (вход) и SI → UI (выход)

**Интерфейс:**
```dart
double toSI(double value, Unit unit);   // UI → SI
double fromSI(double siValue, Unit unit); // SI → UI
```

---

### 3. UI не содержит формул

> **Ни один UI-класс не содержит математических формул**

- Все расчеты в `CalculatorEngine`
- UI только отображает результаты
- Handlers не вычисляют (только оркестрируют)
- `CalculatorWM` — координатор, не калькулятор

**Правильный поток:**
```
UI → CalculatorWM → CalculatorEngine → CalculatorWM → UI
```

---

### 4. Все формулы покрыты тестами

> **Все формулы в CalculatorEngine покрыты unit-тестами**

- Тесты проверяют корректность формул
- Тесты проверяют обработку ошибок
- Тесты используют только SI единицы
- Тесты защищают от регрессий

**Файлы тестов:**
- `test/domain/calculator_engine_test.dart`
- `test/domain/unit_conversion_service_test.dart`

**См. правила тестирования:** `test/domain/README_TESTING_RULES.md`

---

### 5. Новая функция = новый CalculationType

> **Любая новая математическая функция = новый CalculationType в Engine**

- Добавляется в `enum CalculationType`
- Реализуется в `CalculatorEngine`
- Покрывается unit-тестами
- Все параметры в SI единицах

**Пример:**
```dart
enum CalculationType {
  // ... существующие типы
  newFunction, // новый тип
}

// В CalculatorEngine:
CalculationResult _newFunction(CalculationInput input) {
  // Все параметры в SI
  final param_m = input.params['param_m']!;
  // Расчет в SI
  final result = /* формула */;
  return CalculationResult(
    valueSI: result, // результат в SI
    type: CalculationType.newFunction,
  );
}
```

---

### 6. Domain не знает о UI единицах

> **В domain НЕТ inches / feet — только метры**

- Все данные в каталогах в SI
- Конвертация один раз при загрузке
- CLR — единственный радиус (inner/outer вычисляются)
- Нет сервисов ради геометрии — только чистые функции

**Примеры:**
- `PipeCatalog` — все размеры в метрах
- `PipeGeometry` — все размеры в метрах
- `Elbow` — CLR в метрах, угол в радианах
- `geometry.dart` — чистые функции в SI

---

## 🧱 Архитектура

### Правильный поток данных

```
UI (единицы пользователя)
  ↓
CalculatorWM (координатор)
  ↓ toSI()
CalculatorEngine (SI единицы)
  ↓ calculate()
CalculationResult (SI единицы)
  ↓ fromSI()
CalculatorWM
  ↓
UI (единицы пользователя)
```

### Разделение ответственности

| Слой | Ответственность | Запрещено |
|------|----------------|-----------|
| **UI** | Отображение, ввод | Формулы, расчеты |
| **CalculatorWM** | Координация, конвертация | Формулы, единицы в Engine |
| **CalculatorEngine** | Все расчеты | Единицы (кроме SI), UI |
| **UnitConversionService** | Конвертация UI ↔ SI | Формулы, расчеты |
| **Domain** | Чистые данные и функции | UI единицы, сервисы |

---

## ✅ Чек-лист для новых функций

При добавлении новой функции проверь:

- [ ] Добавлен новый `CalculationType` в enum
- [ ] Реализован метод в `CalculatorEngine`
- [ ] Все параметры в SI единицах
- [ ] Результат в SI единицах
- [ ] Добавлены unit-тесты
- [ ] Тесты используют только SI единицы
- [ ] Конвертация единиц в `CalculatorWM`
- [ ] Нет формул в UI или handlers

---

---

## 🛡️ InputMode и операторы (КРИТИЧЕСКИ ВАЖНО)

### ❗ Правило: Operators MUST NOT change InputMode

> **Оператор ≠ режим ввода**

**Жёсткие ограничения:**

1. ❌ **Оператор НЕ МОЖЕТ переключить InputMode в fraction**
2. ❌ **Оператор НЕ МОЖЕТ переключить InputMode в feetInch**
3. ❌ **Оператор НЕ МОЖЕТ переключить InputMode в unitConversion**
4. ✅ **Оператор МОЖЕТ только выйти из fraction/feetInch в normal**

**Архитектурная защита:**

- `InputModePolicy` гарантирует, что оператор не переключает в fraction
- `handleOperator` содержит assert, что оператор не активирует fraction
- `resetInputModes()` вызывается при операторе для выхода из специальных режимов

**Правильный поток:**

```
Нажатие оператора
  ↓
handleOperator() → resetInputModes() (выход из fraction/feetInch)
  ↓
InputModePolicy.resolve() → НЕ переключает в fraction
  ↓
Оператор обрабатывается как математический оператор
```

**Неправильный поток (запрещён):**

```
Нажатие оператора
  ↓
InputModePolicy → fraction ❌ (ЗАПРЕЩЕНО)
```

**См. подробности:** `INPUT_MODE_ARCHITECTURE.md`

---

## 📚 Документация

- `README_SI_CORE.md` — правила SI-ядра
- `README_STEP4.md` — подключение Engine к WM
- `README_STEP5.md` — чистка данных и геометрии
- `README_FINAL_AUDIT.md` — финальный аудит
- `REFACTORING_TODO.md` — итоговый TODO-лист
- `ARCHITECTURE_RULES.md` — этот документ
- `INPUT_MODE_ARCHITECTURE.md` — архитектура InputMode
- `MAIN_SECONDARY_FUNCTIONS_ANALYSIS.md` — анализ основных и второстепенных функций
- `DIVIDE_OPERATOR_FIX.md` — исправление ошибки с оператором ÷

---

**Эти правила гарантируют целостность архитектуры и упрощают поддержку проекта.**
