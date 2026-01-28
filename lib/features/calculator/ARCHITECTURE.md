# 🏗️ Архитектура калькулятора

## 📁 Структура проекта

### Общая структура

```
lib/features/calculator/
├── data/                    # Слой данных
│   ├── repositories/        # Реализации репозиториев
│   └── *.json              # Базы данных (трубы, фитинги)
│
├── domain/                  # Доменный слой (бизнес-логика)
│   ├── calculation/        # Модуль вычислений (разделён на подмодули)
│   │   ├── ast/           # AST (Abstract Syntax Tree)
│   │   ├── input/         # Ввод и парсинг
│   │   ├── formatting/    # Форматирование
│   │   ├── units/         # Единицы измерения
│   │   ├── memory/        # Память калькулятора
│   │   └── core/          # Ядро (операторы, контекст)
│   ├── services/          # Доменные сервисы (чистые, без UI)
│   ├── entities/          # Доменные сущности
│   ├── repositories/      # Интерфейсы репозиториев
│   ├── routing/           # Маршрутизация кнопок
│   └── calculator_engine.dart  # Главный движок вычислений
│
├── presentation/           # Слой представления
│   ├── screens/           # Экраны
│   │   └── calculator/
│   │       ├── engine/    # Движок обработки (бывший handlers)
│   │       ├── layout/    # Layout виджеты
│   │       ├── services/  # UI-зависимые сервисы
│   │       └── widgets/   # UI виджеты
│   ├── widgets/          # Общие виджеты калькулятора
│   └── display/          # Модели отображения
│
└── di/                    # Dependency Injection
    └── calculator_scope.dart
```

---

## 🧩 Детальная структура модулей

### 1. Domain: `calculation/` (модуль вычислений)

#### `ast/` — Abstract Syntax Tree
- `expr_node.dart` — узлы AST
- `expr_token.dart` — токены выражений
- `expression_builder.dart` — построение AST
- `expression_evaluator.dart` — вычисление AST

**Ответственность:** Представление и вычисление математических выражений.

#### `input/` — Ввод и парсинг
- `token_controller.dart` — контроллер токенов
- `calc_token.dart` — типы токенов
- `input_mode.dart` — режимы ввода (normal, fraction, feetInch, unitConversion)
- `display_mode.dart` — режимы отображения
- `draft_fraction.dart` — черновик дроби
- `draft_feet_inch.dart` — черновик футов/дюймов

**Ответственность:** Обработка пользовательского ввода, парсинг, режимы ввода.

#### `formatting/` — Форматирование
- `number_formatter.dart` — форматирование чисел
- `token_formatter.dart` — форматирование токенов

**Ответственность:** Преобразование данных в строки для отображения.

#### `units/` — Единицы измерения
- `unit_chain.dart` — цепочка единиц
- `unit_transform.dart` — преобразования единиц
- `unit_operation.dart` — операции с единицами
- `temperature_units.dart` — единицы температуры
- `button_unit_mapper.dart` — маппинг кнопок на единицы

**Ответственность:** Работа с единицами измерения, конвертация.

#### `memory/` — Память калькулятора
- `memory_register.dart` — регистры памяти

**Ответственность:** Хранение и управление памятью калькулятора.

#### `core/` — Ядро
- `calc_operator.dart` — операторы калькулятора
- `binary_op.dart` — бинарные операции
- `unary_op.dart` — унарные операции
- `operator_policy.dart` — политика операторов
- `calc_context.dart` — контекст вычислений

**Ответственность:** Базовые операции и контекст вычислений.

---

### 2. Domain: `services/` (доменные сервисы)

**Принцип:** Все сервисы в `domain/services/` — чистые, без зависимостей от UI.

**Сервисы:**
- `calculator_expression_service.dart` — работа с выражениями
- `calculator_memory_service.dart` — память калькулятора
- `composite_units_service.dart` — составные единицы
- `unit_conversion_service.dart` — конвертация единиц
- `special_functions_service.dart` — специальные функции (sin, cos, etc.)
- `pipe_bend_service.dart` — расчёты отводов труб
- `pipe_data_service.dart` — данные о трубах
- `hydraulics_service.dart` — гидравлические расчёты
- `paperless_tape_service.dart` — история операций
- `angle_conversion_service.dart` — конвертация углов
- `button_descriptions_service.dart` — описания кнопок
- `fitting_radii_service.dart` — радиусы фитингов

**Исключение:** `calculator_display_service.dart` перемещён в `presentation/screens/calculator/services/`, так как зависит от UI-моделей (`DerivedSection`).

---

### 3. Presentation: `screens/calculator/`

#### `engine/` — Движок обработки (бывший `handlers/`)

**Ответственность:** Обработка пользовательских действий, управление состоянием, политики.

**Основные компоненты:**

- **Handlers (обработчики):**
  - `calculator_input_handler.dart` — обработка ввода
  - `calculator_unit_handler.dart` — обработка единиц
  - `calculator_memory_handler.dart` — обработка памяти
  - `calculator_composite_units_handler.dart` — обработка составных единиц
  - `calculator_special_functions_handler.dart` — обработка специальных функций
  - `calculator_pipe_functions_handler.dart` — обработка функций труб

- **Policies (политики):**
  - `input_mode_policy.dart` — политика режимов ввода
  - `display_policy.dart` — политика отображения
  - `secondary_policy.dart` — политика второстепенных функций
  - `conversion_policy.dart` — политика конвертации
  - `fraction_input_policy.dart` — политика ввода дроби

- **State (состояние):**
  - `calculator_state.dart` — состояние калькулятора
  - `conversion_state.dart` — состояние конвертации
  - `fraction_input.dart` — состояние ввода дроби
  - `display_state.dart` — состояние отображения

- **Context (контекст):**
  - `input_mode_context.dart` — контекст режима ввода
  - `display_context.dart` — контекст отображения
  - `conversion_context.dart` — контекст конвертации
  - `fraction_input_context.dart` — контекст ввода дроби
  - `button_routing_context.dart` — контекст маршрутизации кнопок

- **Updaters (обновляторы):**
  - `calculator_display_updater.dart` — обновление отображения

- **Executors (исполнители):**
  - `conversion_executor.dart` — выполнение конвертации
  - `temperature_converter.dart` — конвертация температуры

#### `layout/` — Layout виджеты

**Ответственность:** Компоновка экрана калькулятора.

- `calculator_portrait_layout.dart` — портретная ориентация
- `calculator_landscape_layout.dart` — ландшафтная ориентация
- `keyboard_calculator.dart` — клавиатура калькулятора

**Принцип:** Layout виджеты используют `Expanded` для заполнения доступного пространства.

#### `services/` — UI-зависимые сервисы

**Ответственность:** Сервисы, которые зависят от UI-моделей.

- `calculator_display_service.dart` — сервис отображения (зависит от `DerivedSection`)

**Принцип:** Сервисы, которые используют UI-модели, должны находиться в `presentation`, а не в `domain`.

#### `widgets/` — UI виджеты

**Ответственность:** Переиспользуемые UI компоненты калькулятора.

- `calculator_display_widget_v2.dart` — виджет отображения
- И другие виджеты...

---

## 🔄 Поток данных

### Обработка нажатия кнопки

```
1. UI (CalculatorButton)
   ↓ onPressed()
2. CalculatorWM.handleButtonPress()
   ↓
3. CalcButtonRouter.route() (domain/routing)
   ↓
4. SecondaryPolicy.resolve() (engine/)
   ↓
5. InputModePolicy.resolve() (engine/)
   ↓
6. CalculatorInputHandler / CalculatorUnitHandler / etc. (engine/)
   ↓
7. CalculatorState (engine/)
   ↓
8. CalculatorEngine.calculate() (domain/)
   ↓
9. CalculatorWM.updateDisplay()
   ↓
10. UI обновляется через ValueNotifier
```

### Вычисление выражения

```
1. CalculatorWM
   ↓ toSI() (UnitConversionService)
2. CalculatorEngine (SI единицы)
   ↓ calculate()
3. CalculationResult (SI единицы)
   ↓ fromSI() (UnitConversionService)
4. CalculatorWM
   ↓
5. CalculatorDisplayService.updateMainResult()
   ↓
6. UI обновляется
```

---

## 🛡️ Архитектурные правила

### 1. CalculatorEngine — только SI

> **CalculatorEngine принимает и возвращает ТОЛЬКО SI единицы**

- ❌ Запрещено: inches, feet, psi, gpm, °F, lb в Engine
- ✅ Разрешено: метры, Паскали, кг, радианы
- Все расчеты внутри Engine выполняются в SI единицах
- Engine не знает о единицах измерения пользователя

**См. подробности:** `domain/ARCHITECTURE_RULES.md`

### 2. UnitConversion — только на границе

> **UnitConversionService используется ТОЛЬКО на границе UI/SI**

- Конвертация выполняется в `CalculatorWM`
- Engine не знает о единицах измерения
- Все расчеты внутри Engine в SI
- Конвертация: UI → SI (вход) и SI → UI (выход)

### 3. UI не содержит формул

> **Ни один UI-класс не содержит математических формул**

- Все расчеты в `CalculatorEngine`
- UI только отображает результаты
- Engine не вычисляет (только оркестрирует)
- `CalculatorWM` — координатор, не калькулятор

### 4. Operators MUST NOT change InputMode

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

**См. подробности:** `INPUT_MODE_ARCHITECTURE.md`, `INPUT_MODE_ARCHITECTURAL_FIX.md`

### 5. Domain services — без UI зависимостей

> **Сервисы в `domain/services/` не должны зависеть от UI**

- ❌ Запрещено: импорты из `presentation/`
- ❌ Запрещено: `ValueNotifier`, `BuildContext`, `Widget`
- ✅ Разрешено: чистые функции, данные, интерфейсы

**Исключение:** `CalculatorDisplayService` находится в `presentation/screens/calculator/services/`, так как зависит от `DerivedSection` (UI-модель).

---

## 📊 Разделение ответственности

| Слой | Ответственность | Запрещено |
|------|----------------|-----------|
| **UI** | Отображение, ввод | Формулы, расчеты |
| **CalculatorWM** | Координация, конвертация | Формулы, единицы в Engine |
| **CalculatorEngine** | Все расчеты | Единицы (кроме SI), UI |
| **UnitConversionService** | Конвертация UI ↔ SI | Формулы, расчеты |
| **Domain** | Чистые данные и функции | UI единицы, сервисы |
| **Engine** | Обработка действий, политики | Формулы, расчеты |
| **Services (domain)** | Бизнес-логика без UI | UI зависимости |
| **Services (presentation)** | UI-зависимая логика | Формулы, расчеты |

---

## 🔍 Ключевые компоненты

### CalculatorEngine

**Расположение:** `domain/calculator_engine.dart`

**Ответственность:**
- Единая точка всех математических расчетов
- Работает только с SI единицами
- Не знает о UI

**Интерфейс:**
```dart
CalculationResult calculate(CalculationInput input);
```

### CalculatorWM

**Расположение:** `presentation/screens/calculator/calculator_wm.dart`

**Ответственность:**
- Координация между UI и Engine
- Конвертация единиц (UI ↔ SI)
- Управление состоянием
- Обработка действий пользователя

### CalculatorState

**Расположение:** `presentation/screens/calculator/engine/calculator_state.dart`

**Ответственность:**
- Инкапсуляция состояния калькулятора
- Связь между handlers и сервисами
- ValueNotifier для UI

### InputModePolicy

**Расположение:** `presentation/screens/calculator/engine/input_mode_policy.dart`

**Ответственность:**
- Единственное место принятия решений о переходах InputMode
- Защита от неправильных переходов
- Чистый decision-layer

**Правило:** Оператор НЕ МОЖЕТ переключить InputMode в fraction.

**См. также:** `presentation/screens/calculator/engine/INPUT_MODE_FSM_ARCHITECTURE.md` — идеальная модель InputMode как FSM, которая архитектурно исключает баги вида "цифры после скобки".

---

## 📚 Связанная документация

- `domain/ARCHITECTURE_RULES.md` — основные правила архитектуры
- `INPUT_MODE_ARCHITECTURE.md` — архитектура InputMode
- `INPUT_MODE_ARCHITECTURAL_FIX.md` — архитектурный фикс для операторов
- `presentation/screens/calculator/engine/INPUT_MODE_FSM_ARCHITECTURE.md` — **Идеальная модель InputMode как FSM** (защита от багов вида "цифры после скобки")
- `MAIN_SECONDARY_FUNCTIONS_ANALYSIS.md` — анализ основных и второстепенных функций
- `DIVIDE_OPERATOR_FIX.md` — исправление ошибки с оператором ÷
- `domain/README_SI_CORE.md` — правила SI-ядра
- `domain/README_STEP4.md` — подключение Engine к WM
- `domain/README_STEP5.md` — чистка данных и геометрии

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
- [ ] Нет формул в UI или engine
- [ ] Оператор не меняет InputMode (если добавляется новый оператор)
- [ ] Сервис находится в правильном слое (domain vs presentation)

---

## 🎯 История рефакторинга

### ШАГ 1: Разложить `domain/calculation/` на подпапки
- ✅ Созданы подпапки: `ast/`, `input/`, `formatting/`, `units/`, `memory/`, `core/`
- ✅ Файлы перемещены в соответствующие подпапки
- ✅ Импорты обновлены

### ШАГ 2: Разделить `domain/services/`
- ✅ `CalculatorDisplayService` перемещён в `presentation/screens/calculator/services/`
- ✅ Причина: зависимость от UI-моделей (`DerivedSection`)

### ШАГ 3: Переименовать `handlers` → `engine`
- ✅ Папка `handlers/` переименована в `engine/`
- ✅ Все импорты обновлены
- ✅ Документация обновлена

### ШАГ 4: Переместить layout виджеты
- ✅ `calculator_landscape_layout.dart` → `presentation/screens/calculator/layout/`
- ✅ `calculator_portrait_layout.dart` → `presentation/screens/calculator/layout/`
- ✅ `keyboard_calculator.dart` → `presentation/screens/calculator/layout/`
- ✅ Импорты обновлены

### ШАГ 5: Добавить документацию
- ✅ Создан `ARCHITECTURE.md` с полным описанием структуры

---

**Эта архитектура обеспечивает чистоту разделения слоёв, масштабируемость и простоту поддержки.**
