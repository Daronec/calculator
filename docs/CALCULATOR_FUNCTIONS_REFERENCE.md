# Технический справочник функций калькулятора Pipe Trades Pro

**Версия:** 1.0  
**Дата:** 2024  
**Назначение:** Подробное описание всех функций, сервисов и API калькулятора для разработчиков

---

## Содержание

1. [Архитектура калькулятора](#1-архитектура-калькулятора)
2. [Сервисы калькулятора](#2-сервисы-калькулятора)
3. [Обработчики функций](#3-обработчики-функций)
4. [Функции калькулятора](#4-функции-калькулятора)
5. [Зависимости между компонентами](#5-зависимости-между-компонентами)
6. [Примеры использования](#6-примеры-использования)

---

## 1. Архитектура калькулятора

### 1.1 Общая структура

Калькулятор построен на архитектуре Clean Architecture с разделением на слои:

- **Presentation Layer** (`lib/features/calculator/presentation/`)
  - `CalculatorWM` - WidgetModel для управления UI и обработки событий
  - `CalculatorScreen` - UI экран калькулятора
  - `handlers/` - Обработчики специфических функций

- **Domain Layer** (`lib/features/calculator/domain/`)
  - `services/` - Бизнес-логика и сервисы
  - `entities/` - Доменные сущности

- **Data Layer** (`lib/features/calculator/data/`)
  - JSON базы данных (трубы, фитинги)

### 1.2 Dependency Injection

Все сервисы инжектируются через `CalculatorScope`:

```dart
CalculatorScope(
  calculatorRepository,
  calculationHistoryRepository,
  expressionService,          // Управление выражениями
  compositeUnitsService,       // Составные единицы
  conversionService,          // Конвертация единиц
  memoryService,              // Память
  functionsService,           // Математические функции
  displayService,             // Отображение
  pipeBendService,            // Расчеты отводов
  pipeDataService,            // Данные о трубах
  hydraulicsService,          // Гидравлика
  paperlessTapeService,       // История операций
  angleConversionService,     // Конвертация углов
  buttonDescriptionsService,  // Описания кнопок
  fittingRadiiService,        // Радиусы фитингов
)
```

---

## 2. Сервисы калькулятора

### 2.1 CalculatorExpressionService

**Назначение:** Управление математическими выражениями и их вычисление.

**Интерфейс:** `ICalculatorExpressionService`

**Основные методы:**

#### `addCharacter(String character)`
Добавляет символ к выражению.

**Параметры:**
- `character` - символ для добавления (цифра, оператор, скобка)

**Пример:**
```dart
service.addCharacter('5');
service.addCharacter('+');
service.addCharacter('3');
// expression = "5+3"
```

#### `calculate(String expression)`
Вычисляет математическое выражение.

**Параметры:**
- `expression` - строка с математическим выражением

**Возвращает:** `Future<String>` - результат вычисления или "Ошибка"

**Пример:**
```dart
final result = await service.calculate('2+3*4');
// result = "14"
```

#### `addFunction(String function)`
Добавляет математическую функцию к выражению.

**Параметры:**
- `function` - название функции (sin, cos, tan, sqrt, ln, log)

**Пример:**
```dart
service.addFunction('sin');
// expression = "sin("
```

#### `addConstant(String constant)`
Добавляет математическую константу к выражению.

**Параметры:**
- `constant` - константа (π, e)

**Пример:**
```dart
service.addConstant('3.14159'); // π
```

#### `processFunctions(String expression)`
Обрабатывает математические функции в выражении.

**Параметры:**
- `expression` - выражение с функциями

**Возвращает:** `String` - выражение с вычисленными функциями

**Поддерживаемые функции:**
- `sin(x)`, `cos(x)`, `tan(x)` - тригонометрические (в градусах)
- `ln(x)`, `log(x)` - логарифмы
- `sqrt(x)` - квадратный корень
- `exp(x)` - экспонента

#### `evaluateWithParentheses(String expression)`
Вычисляет выражение со скобками.

**Параметры:**
- `expression` - выражение со скобками

**Возвращает:** `double` - результат вычисления

**Пример:**
```dart
final result = service.evaluateWithParentheses('(2+3)*4');
// result = 20.0
```

---

### 2.2 CompositeUnitsService

**Назначение:** Работа с составными единицами измерения (Feet/Inch с дробями).

**Интерфейс:** `ICompositeUnitsService`

**Основные свойства:**
- `feetValue` - значение футов
- `inchValue` - значение дюймов
- `fractionNumerator` - числитель дроби
- `fractionDenominator` - знаменатель дроби
- `hasFeetInchInput` - флаг режима ввода составных единиц
- `waitingForSecondUnit` - ожидание ввода второй единицы

**Основные методы:**

#### `handleFeetConversion(double value, String expression, bool hasOperator)`
Обрабатывает нажатие кнопки Feet.

**Параметры:**
- `value` - значение футов
- `expression` - текущее выражение
- `hasOperator` - есть ли оператор в выражении

**Логика:**
- Если есть оператор, создает новые составные единицы
- Устанавливает `waitingForSecondUnit = true` для ожидания Inch

#### `handleInchConversion(double value, bool waitingForSecondUnit)`
Обрабатывает нажатие кнопки Inch.

**Параметры:**
- `value` - значение дюймов
- `waitingForSecondUnit` - ожидается ли ввод Inch после Feet

**Логика:**
- Если `waitingForSecondUnit = true`, создает составные единицы (Feet + Inch)
- Автоматически включает режим ввода дроби

#### `calculateCompositeOperation(...)`
Вычисляет операцию между двумя составными единицами.

**Параметры:**
- `feet1, inches1, numerator1, denominator1` - первая единица
- `feet2, inches2, numerator2, denominator2` - вторая единица
- `operation` - операция ('add', 'subtract', 'multiply', 'divide')

**Возвращает:** `Map<String, double>` с ключами: 'feet', 'inches', 'numerator', 'denominator'

**Пример:**
```dart
final result = service.calculateCompositeOperation(
  2, 6, 0, 1,  // 2' 6"
  1, 3, 0, 1,  // 1' 3"
  'add',
);
// result = {'feet': 3.0, 'inches': 9.0, 'numerator': 0.0, 'denominator': 1.0}
```

#### `parseFromString(String input)`
Парсит строку формата ft-in-frac.

**Параметры:**
- `input` - строка в формате "5' 3 1/2"" или "5' 3.5""

**Возвращает:** `bool` - успешность парсинга

**Поддерживаемые форматы:**
- `"5' 3 1/2""` - футы, дюймы и дробь
- `"5' 3""` - футы и дюймы
- `"3 1/2""` - только дюймы с дробью
- `"3.5""` - только дюймы в десятичном формате

---

### 2.3 UnitConversionService

**Назначение:** Конвертация единиц измерения.

**Интерфейс:** `IUnitConversionService`

**Основные методы:**

#### `convert(double value, String fromUnit, String toUnit)`
Конвертирует значение из одной единицы в другую.

**Параметры:**
- `value` - значение для конвертации
- `fromUnit` - исходная единица
- `toUnit` - целевая единица

**Возвращает:** `double` - конвертированное значение

**Поддерживаемые единицы:**

**Длина:**
- `feet`, `ft`, `inch`, `in`, `mm`, `cm`, `m`, `km`, `yard`

**Объем:**
- `cubic feet`, `cu ft`, `cubic inch`, `cu in`, `cubic meter`, `cu m`, `liter`, `l`, `gallon`

**Масса:**
- `pound`, `lb`, `kg`, `gram`, `g`, `ounce`, `oz`

**Температура:**
- `celsius`, `c`, `fahrenheit`, `f`, `kelvin`, `k`

**Давление:**
- `psi`, `pa`, `bar`, `atm`

**Скорость:**
- `mph`, `m/s`, `km/h`, `ft/s`

**Поток:**
- `cfm`, `cfs`, `gpm`, `m3/s`, `l/s`

**Пример:**
```dart
final meters = service.convert(5, 'feet', 'm');
// meters = 1.524
```

#### `getConversionFactor(String fromUnit, String toUnit)`
Получает коэффициент конвертации между единицами.

**Возвращает:** `double` - коэффициент умножения

**Пример:**
```dart
final factor = service.getConversionFactor('feet', 'inch');
// factor = 12.0
```

---

### 2.4 CalculatorMemoryService

**Назначение:** Работа с памятью калькулятора.

**Интерфейс:** `ICalculatorMemoryService`

**Основные методы:**

#### `storeToMemory(String value, String unit)`
Сохраняет значение в основную память.

**Параметры:**
- `value` - значение для сохранения
- `unit` - единица измерения

#### `recallFromMemory()`
Извлекает значение из основной памяти.

**Возвращает:** `String` - сохраненное значение или "0"

#### `addToMemory(double value)`
Добавляет значение к памяти (M+).

**Параметры:**
- `value` - значение для добавления

#### `subtractFromMemory(double value)`
Вычитает значение из памяти (M-).

**Параметры:**
- `value` - значение для вычитания

#### `clearMemory()`
Очищает основную память.

#### `storeToRegister(int register, String value, String unit)`
Сохраняет значение в регистр M1-M9.

**Параметры:**
- `register` - номер регистра (1-9)
- `value` - значение
- `unit` - единица измерения

#### `recallFromRegister(int register)`
Извлекает значение из регистра M1-M9.

**Параметры:**
- `register` - номер регистра (1-9)

**Возвращает:** `String` - значение или "0"

---

### 2.5 SpecialFunctionsService

**Назначение:** Математические функции (тригонометрия, геометрия).

**Интерфейс:** `ISpecialFunctionsService`

**Основные методы:**

#### Тригонометрические функции

**`sin(double value)`**
Вычисляет синус угла в градусах.

**`cos(double value)`**
Вычисляет косинус угла в градусах.

**`tan(double value)`**
Вычисляет тангенс угла в градусах.

**`asin(double value)`**
Вычисляет арксинус (возвращает градусы).

**Параметры:**
- `value` - значение в диапазоне [-1, 1]

**`acos(double value)`**
Вычисляет арккосинус (возвращает градусы).

**`atan(double value)`**
Вычисляет арктангенс (возвращает градусы).

#### Степени и корни

**`sqrt(double value)`**
Вычисляет квадратный корень.

**`pow(double base, double exponent)`**
Возводит число в степень.

#### Логарифмы

**`log(double value)`**
Вычисляет десятичный логарифм.

**`ln(double value)`**
Вычисляет натуральный логарифм.

#### Геометрические функции

**`circleArea(double radius)`**
Вычисляет площадь круга.

**Формула:** `A = π * r²`

**`circleCircumference(double radius)`**
Вычисляет длину окружности.

**Формула:** `C = 2πr`

**`arcLength(double radius, double angle)`**
Вычисляет длину дуги.

**Формула:** `L = r * angle_rad`

**Параметры:**
- `radius` - радиус
- `angle` - угол в градусах

**`angleSlope(double rise, double run)`**
Вычисляет угол наклона.

**Формула:** `angle = atan(rise / run)`

**Возвращает:** угол в градусах

#### Функции для труб

**`areaCircleSqInchFromId(double idInch)`**
Вычисляет площадь внутреннего сечения трубы.

**Формула:** `A = π * (ID/2)²`

**`volumeCubicFeetPerFootFromIdInch(double idInch)`**
Вычисляет объем трубы на фут.

**`gallonsPerFootFromIdInch(double idInch)`**
Вычисляет галлоны на фут.

**`filledWeightPerFoot({required double pipePoundPerFt, required double idInch, required double fluidPoundPerGallon})`**
Вычисляет вес наполненной трубы на фут.

**Формула:** `weight = pipeWeight + (fluidDensity * volume)`

---

### 2.6 PipeBendService

**Назначение:** Расчеты отводов труб (RUN, OFST, TRAV).

**Интерфейс:** `IPipeBendService`

**Основные методы:**

#### `calculateTravelFromRunOffset({required double run, required double offset})`
Вычисляет TRAV (гипотенузу) из RUN и OFST.

**Формула:** `TRAV = √(RUN² + OFST²)`

**Возвращает:** `double` - длина TRAV в дюймах

**Пример:**
```dart
final trav = service.calculateTravelFromRunOffset(run: 12, offset: 10);
// trav ≈ 15.620
```

#### `calculateAngleFromRunOffset({required double run, required double offset})`
Вычисляет угол из RUN и OFST.

**Формула:** `angle = atan(OFST / RUN)`

**Возвращает:** `double` - угол в градусах

#### `calculateRunFromTravelOffset({required double travel, required double offset})`
Вычисляет RUN из TRAV и OFST.

**Формула:** `RUN = √(TRAV² - OFST²)`

#### `calculateOffsetFromTravelRun({required double travel, required double run})`
Вычисляет OFST из TRAV и RUN.

**Формула:** `OFST = √(TRAV² - RUN²)`

#### `calculateCut({required double travel, required double takeOut, required double gap})`
Вычисляет длину обрезаемой трубы (CUT).

**Формула:** `CUT = TRAV - TO - GAP`

**Параметры:**
- `travel` - длина TRAV
- `takeOut` - Take Out (TO)
- `gap` - зазор сварщика

#### `calculateInnerArc({required double innerRadius, required double angleDegrees})`
Вычисляет внутреннюю дугу (IARC).

**Формула:** `IARC = innerRadius * angle_rad`

#### `calculateCenterArc({required double centerRadius, required double angleDegrees})`
Вычисляет центральную дугу (CARC).

**Формула:** `CARC = centerRadius * angle_rad`

#### `calculateOuterArc({required double outerRadius, required double angleDegrees})`
Вычисляет внешнюю дугу (OARC).

**Формула:** `OARC = outerRadius * angle_rad`

---

### 2.7 HydraulicsService

**Назначение:** Гидравлические расчеты (поток, скорость, падение напора).

**Интерфейс:** `IHydraulicsService`

**Основные методы:**

#### `gpmFromVelocity({required double velocityFps, required double idInch})`
Вычисляет объемный расход (Q) в GPM из скорости и внутреннего диаметра.

**Формула:** `Q_gpm = V_fps * A_in2 * 448.831`

где `A_in2 = π * (ID/2)²`

**Параметры:**
- `velocityFps` - скорость в футах в секунду
- `idInch` - внутренний диаметр в дюймах

**Возвращает:** `double` - расход в GPM

**Пример:**
```dart
final gpm = service.gpmFromVelocity(velocityFps: 5, idInch: 3.826);
// gpm ≈ 13.47
```

#### `velocityFromGpm({required double gpm, required double idInch})`
Вычисляет скорость в FPS из расхода и внутреннего диаметра.

**Формула:** `V_fps = Q_gpm / (A_in2 * 448.831)`

#### `reynolds({required double velocityFps, required double idInch, required double kinematicViscosity})`
Вычисляет число Рейнольдса.

**Формула:** `Re = (V * D) / ν`

где:
- `V` - скорость в м/с
- `D` - диаметр в м
- `ν` - кинематическая вязкость в м²/с

**Параметры:**
- `velocityFps` - скорость в футах в секунду
- `idInch` - внутренний диаметр в дюймах
- `kinematicViscosity` - кинематическая вязкость в м²/с

#### `swameeJain({required double roughnessInch, required double idInch, required double reynoldsNumber})`
Вычисляет коэффициент трения по формуле Swamee-Jain.

**Формула:** `f = 0.25 / (log₁₀((e/(3.7D)) + (5.74/Re^0.9)))²`

**Параметры:**
- `roughnessInch` - шероховатость в дюймах
- `idInch` - внутренний диаметр в дюймах
- `reynoldsNumber` - число Рейнольдса

#### `darcyWeisbachHeadLoss({required double frictionFactor, required double lengthFt, required double velocityFps, required double idInch})`
Вычисляет падение напора по формуле Darcy-Weisbach.

**Формула:** `h_f = f * (L/D) * (V² / (2g))`

где:
- `h_f` - падение напора в футах
- `L` - длина трубы в футах
- `D` - диаметр в дюймах
- `V` - скорость в футах в секунду
- `g` = 32.174 ft/s²

#### `areaFromId(double idInch)`
Вычисляет площадь внутреннего сечения трубы.

**Формула:** `A = π * (ID/2)²`

---

### 2.8 PipeDataService

**Назначение:** Работа с данными о трубах из JSON базы данных.

**Интерфейс:** `IPipeDataService`

**Основные методы:**

#### `loadDatabase()`
Загружает базу данных труб из JSON файла.

**Файл:** `lib/features/calculator/data/pipes_database.json`

**Структура JSON:**
```json
{
  "STEEL": {
    "4.0": {
      "nominalInch": 4.0,
      "odInch": 4.5,
      "idInch": 3.826,
      "thkInch": 0.337,
      "poundPerFoot": 14.62,
      "areaSqInch": 11.5
    }
  }
}
```

#### `lookupPipe(String material, double nominalSize)`
Находит спецификацию трубы по материалу и размеру.

**Параметры:**
- `material` - материал трубы (STEEL, COPPER, PVC и т.д.)
- `nominalSize` - номинальный размер в дюймах

**Возвращает:** `PipeSpec?` - спецификация трубы или null

**Пример:**
```dart
final spec = service.lookupPipe('STEEL', 4.0);
// spec.odInch = 4.5
// spec.idInch = 3.826
```

#### `getAvailableMaterials()`
Получает список доступных материалов.

**Возвращает:** `List<String>` - список материалов

#### `getAvailableSizes(String material)`
Получает список доступных размеров для материала.

**Параметры:**
- `material` - материал трубы

**Возвращает:** `List<double>` - список размеров

---

### 2.9 AngleConversionService

**Назначение:** Конвертация углов между форматами DMS и DEG.

**Интерфейс:** `IAngleConversionService`

**Основные методы:**

#### `convertDegToDms(double decimalDegrees)`
Конвертирует десятичные градусы в формат DMS.

**Параметры:**
- `decimalDegrees` - угол в десятичных градусах

**Возвращает:** `Map<String, int>` с ключами: 'degrees', 'minutes', 'seconds'

**Пример:**
```dart
final dms = service.convertDegToDms(45.5042);
// dms = {'degrees': 45, 'minutes': 30, 'seconds': 15}
```

#### `convertDmsToDeg({required int degrees, required int minutes, required double seconds})`
Конвертирует DMS в десятичные градусы.

**Параметры:**
- `degrees` - градусы
- `minutes` - минуты (0-59)
- `seconds` - секунды (0-59.999...)

**Возвращает:** `double` - угол в десятичных градусах

**Формула:** `DEG = degrees + minutes/60 + seconds/3600`

#### `parseDmsString(String dmsString)`
Парсит строку в формате DMS и конвертирует в десятичные градусы.

**Поддерживаемые форматы:**
- `"45°30'15""` - с символами
- `"45 30 15"` - разделенные пробелами
- `"45.30.15"` - разделенные точками

#### `formatDms({required int degrees, required int minutes, required double seconds})`
Форматирует DMS в строку.

**Формат:** `"45°30'15.5""`

---

### 2.10 FittingRadiiService

**Назначение:** Работа с базой данных радиусов фитингов.

**Интерфейс:** `IFittingRadiiService`

**Основные методы:**

#### `loadDatabase()`
Загружает базу данных радиусов фитингов из JSON файла.

**Файл:** `lib/features/calculator/data/fitting_radii_database.json`

**Структура JSON:**
```json
{
  "STEEL": {
    "LONG_RADIUS": {
      "4.0": {
        "innerRadius": 3.0,
        "centerRadius": 4.5,
        "outerRadius": 6.0
      }
    }
  }
}
```

#### `lookupFittingRadius({required String material, required String elbowType, required double pipeSize})`
Находит радиусы фитинга по материалу, типу отвода и размеру.

**Параметры:**
- `material` - материал (STEEL, COPPER и т.д.)
- `elbowType` - тип отвода ('LONG_RADIUS' или 'SHORT_RADIUS')
- `pipeSize` - размер трубы в дюймах

**Возвращает:** `FittingRadius?` - радиусы фитинга или null

**Пример:**
```dart
final radius = service.lookupFittingRadius(
  material: 'STEEL',
  elbowType: 'LONG_RADIUS',
  pipeSize: 4.0,
);
// radius.innerRadius = 3.0
// radius.centerRadius = 4.5
// radius.outerRadius = 6.0
```

---

### 2.11 PaperlessTapeService

**Назначение:** Хранение истории операций калькулятора.

**Интерфейс:** `IPaperlessTapeService`

**Особенность:** Статический синглтон для глобального доступа.

**Основные методы:**

#### `addEntry(String entry)`
Добавляет запись в ленту.

**Параметры:**
- `entry` - строка с записью операции

**Особенности:**
- Запись добавляется в начало списка (самая новая первая)
- Максимальный размер ленты: 30 записей
- При превышении лимита удаляется самая старая запись

#### `getEntries()`
Получает все записи ленты.

**Возвращает:** `List<String>` - список записей (от новых к старым)

#### `clear()`
Очищает ленту.

**Свойства:**
- `entryCount` - количество записей
- `maxSize` - максимальный размер (30)
- `isEmpty` - пуста ли лента
- `isFull` - заполнена ли лента

---

### 2.12 CalculatorDisplayService

**Назначение:** Форматирование и управление отображением.

**Интерфейс:** `ICalculatorDisplayService`

**Основные методы:**

#### `formatResult(double value)`
Форматирует результат для отображения.

**Особенности:**
- Целые числа отображаются без `.0` (5 вместо 5.0)
- Убираются лишние нули в конце

#### `formatCompositeUnits(double feet, double inches, double numerator, double denominator)`
Форматирует составные единицы для отображения.

**Формат:** `"5' 3 1/2""`

#### `formatFraction(double numerator, double denominator)`
Форматирует дробь для отображения.

**Формат:** `"1/2"` или `"3/8"`

---

### 2.13 ButtonDescriptionsService

**Назначение:** Хранение описаний функций кнопок.

**Интерфейс:** `IButtonDescriptionsService`

**Основные методы:**

#### `getDescription(String mainText, String secondText)`
Получает описание функции кнопки.

**Параметры:**
- `mainText` - основной текст кнопки
- `secondText` - второстепенный текст кнопки

**Возвращает:** `String?` - описание функции или null

**Формат описания:**
- Описание основной функции
- Описание второстепенной функции (если есть)
- Инструкции по использованию
- Примеры

---

## 3. Обработчики функций

### 3.1 CalculatorPipeFunctionsHandler

**Назначение:** Обработка функций труб (Offset, Run, Travel, Pipe Material, Pipe Size).

**Расположение:** `lib/features/calculator/presentation/screens/calculator/handlers/calculator_pipe_functions_handler.dart`

**Хранимые значения:**
- `storedRun` - сохраненное значение RUN
- `storedOffset` - сохраненное значение OFST
- `storedTravel` - сохраненное значение TRAV
- `storedAngle` - вычисленный угол из Offset/Run (в градусах)
- `currentPipeMaterial` - текущий материал трубы
- `currentPipeSize` - текущий размер трубы
- `currentPipeSpec` - спецификация текущей трубы
- `currentElbowType` - тип отвода (LONG_RADIUS или SHORT_RADIUS)
- `currentRollAngle` - угол поворота (Roll)
- `storedGap` - зазор сварщика (Welder's Gap)

**Основные методы:**

#### `handleOffset({required double value, ...})`
Обрабатывает функцию Offset.

**Логика:**
1. Сохраняет значение OFST
2. Если есть RUN, вычисляет TRAV и угол
3. Если есть TRAV, вычисляет RUN и угол
4. Иначе просто сохраняет OFST

#### `handleRun({required double value, ...})`
Обрабатывает функцию Run.

**Логика:**
1. Сохраняет значение RUN
2. Если есть OFST, вычисляет TRAV и угол
3. Если есть TRAV, вычисляет OFST и угол
4. Иначе просто сохраняет RUN

#### `handleTravel({required double value, ...})`
Обрабатывает функцию Travel.

**Логика:**
1. Если есть RUN и OFST, вычисляет TRAV и угол
2. Если есть RUN, вычисляет OFST и угол
3. Если есть OFST, вычисляет RUN и угол
4. Иначе просто сохраняет TRAV

#### `handlePipeMaterial({...})`
Обрабатывает выбор материала трубы.

**Логика:**
- Показывает список доступных материалов
- Сохраняет выбранный материал

#### `handlePipeSize({required double value, ...})`
Обрабатывает выбор размера трубы.

**Логика:**
1. Если материал не выбран, использует первый доступный
2. Ищет спецификацию трубы в базе данных
3. Сохраняет размер и спецификацию
4. Отображает информацию о трубе (OD, ID, вес)

#### `reset()`
Сбрасывает все сохраненные значения.

---

## 4. Функции калькулятора

### 4.1 Базовые операции

Все базовые операции обрабатываются через `CalculatorExpressionService`:

- **Сложение** (`+`) - `addCharacter('+')`
- **Вычитание** (`-`) - `addCharacter('-')`
- **Умножение** (`×`) - `addCharacter('×')`
- **Деление** (`÷`) - `addCharacter('÷')`
- **Равно** (`=`) - `calculate(expression)`

### 4.2 Математические функции

#### Тригонометрические функции

**Активация:** Нажатие кнопки функции (sin, cos, tan)

**Обработка:** `_handleSpecialFunction` → `SpecialFunctionsService`

**Пример:**
```dart
// Пользователь вводит: 90, нажимает sin
functionsService.sin(90); // = 1.0
```

**Обратные функции (ArcSin, ArcCos, ArcTan):**

**Активация:** `Conv` + кнопка функции

**Пример:**
```dart
// Пользователь вводит: 1, нажимает Conv + Cos
functionsService.acos(1); // = 0°
```

#### Степени и корни

**Квадратный корень (√x):**
- Активация: кнопка `√x`
- Метод: `functionsService.sqrt(value)`

**Квадрат (x²):**
- Активация: кнопка `X2`
- Метод: `functionsService.pow(value, 2)`

**Степень (^):**
- Активация: кнопка `^`
- Обработка: `expressionService.processPower(expression)`

**Обратное значение (1/x):**
- Активация: `Conv` + `÷`
- Метод: `functionsService.reciprocal(value)`

### 4.3 Функции Pipe Trades Pro

#### Offset (OFST)

**Активация:** Кнопка `Offset`

**Обработчик:** `_handleOffsetFunction()` → `CalculatorPipeFunctionsHandler.handleOffset()`

**Логика:**
1. Получает текущее значение из выражения
2. Вызывает `handler.handleOffset()`
3. Если есть RUN, вычисляет TRAV и угол
4. Отображает результат

**Пример:**
```dart
// Пользователь вводит: 10, нажимает Offset
// Результат: OFST: 10" сохранено
// Если есть RUN=12, вычисляется TRAV≈15.62" и угол≈39.81°
```

#### Run

**Активация:** Кнопка `Run`

**Обработчик:** `_handleRunFunction()` → `CalculatorPipeFunctionsHandler.handleRun()`

**Логика:**
1. Получает текущее значение
2. Вызывает `handler.handleRun()`
3. Если есть OFST, вычисляет TRAV и угол
4. Отображает результат

#### Travel (TRAV)

**Активация:** Кнопка `Travel`

**Обработчик:** `_handleTravelFunction()` → `CalculatorPipeFunctionsHandler.handleTravel()`

**Логика:**
1. Получает текущее значение
2. Вызывает `handler.handleTravel()`
3. Вычисляет недостающие значения (RUN или OFST)
4. Отображает результат

#### Cutback

**Активация:** `Conv` + `Run`

**Обработчик:** `_handleCutbackFunction()`

**Логика:**
1. Получает значение TO (Take Out) из выражения
2. Использует сохраненные значения:
   - `storedTravel` (TRAV)
   - `storedGap` (Welder's Gap)
3. Вычисляет: `CUT = TRAV - TO - GAP`
4. Отображает результат

**Пример:**
```dart
// TRAV = 15.62", TO = 3.125", GAP = 0"
// CUT = 15.62 - 3.125 - 0 = 12.495"
```

#### Welder's Gap

**Активация:** `Conv` + `Offset`

**Обработчик:** `_handleWeldersGapFunction()`

**Логика:**
1. Получает значение зазора из выражения
2. Сохраняет в `handler.storedGap`
3. Отображает результат

#### Roll

**Активация:** `Conv` + `Travel`

**Обработчик:** `_handleRollFunction()`

**Логика:**
1. Получает угол поворота из выражения
2. Сохраняет в `handler.currentRollAngle`
3. Отображает результат

#### T.O./Arc

**Активация:** `Conv` + `Angle/Slope`

**Обработчик:** `_handleToArcFunction()`

**Логика:**
1. Получает угол из:
   - `handler.storedAngle` (вычисленный из Offset/Run)
   - `currentUnit.value` (если содержит "Angle:")
   - `expression.value` или `result.value`
   - По умолчанию: 90°
2. Получает радиусы фитинга из `FittingRadiiService`
3. Вычисляет:
   - IARC = innerRadius * angle_rad
   - CARC = centerRadius * angle_rad
   - OARC = outerRadius * angle_rad
   - TO = CARC (для угла изгиба)
4. Отображает результат

**Пример:**
```dart
// Материал: STEEL, Размер: 4", Тип: LONG_RADIUS, Угол: 39.81°
// innerRadius = 3.0", centerRadius = 4.5", outerRadius = 6.0"
// IARC = 3.0 * (39.81° * π/180) ≈ 2.084"
// CARC = 4.5 * (39.81° * π/180) ≈ 3.125"
// OARC = 6.0 * (39.81° * π/180) ≈ 4.167"
// TO = 3.125"
```

#### Pipe Material

**Активация:** Кнопка `Pipe Mat'l`

**Обработчик:** `_handlePipeMaterialFunction()`

**Логика:**
1. Показывает диалог `PipeMaterialDialog`
2. Пользователь выбирает материал
3. Сохраняет в `handler.currentPipeMaterial`
4. Отображает выбранный материал

#### Pipe Size

**Активация:** Кнопка `Pipe Size`

**Обработчик:** `_handlePipeSizeFunction()`

**Логика:**
1. Показывает диалог `PipeSizeDialog` с размерами для текущего материала
2. Пользователь выбирает размер
3. Загружает спецификацию из `PipeDataService`
4. Сохраняет в `handler.currentPipeSize` и `handler.currentPipeSpec`
5. Отображает информацию о трубе (OD, ID, вес)

#### Elbow Type

**Активация:** `Conv` + `Pipe Mat'l`

**Обработчик:** `_handleElbowTypeFunction()`

**Логика:**
1. Показывает диалог `ElbowTypeDialog`
2. Пользователь выбирает тип (Long Radius или Short Radius)
3. Сохраняет в `handler.currentElbowType`
4. Отключает режим конвертации
5. Отображает выбранный тип

### 4.4 Гидравлические функции

#### Flow (Расход)

**Активация:** `Conv` + `(`

**Обработчик:** `_handleFlowFunction()`

**Логика:**
1. Получает скорость (FPS) из выражения
2. Если есть выбранная труба, использует ID из `handler.currentPipeSpec`
3. Иначе использует значение как ID
4. Вычисляет: `GPM = velocity * area * 448.831`
5. Отображает результат

**Пример:**
```dart
// Скорость: 5 FPS, ID: 3.826"
// GPM ≈ 13.47
```

#### Velocity (Скорость)

**Активация:** `Conv` + `)`

**Обработчик:** `_handleVelocityFunction()`

**Логика:**
1. Получает расход (GPM) из выражения
2. Если есть выбранная труба, использует ID из `handler.currentPipeSpec`
3. Иначе использует значение как ID
4. Вычисляет: `V_fps = GPM / (area * 448.831)`
5. Отображает результат

#### Area (Площадь)

**Активация:** `Conv` + `√x`

**Обработчик:** `_handleAreaFunction()`

**Логика:**
1. Если есть выбранная труба:
   - Использует ID из `handler.currentPipeSpec`
   - Вычисляет: `A = π * (ID/2)²`
2. Иначе:
   - Использует значение из выражения как диаметр
   - Вычисляет площадь круга
3. Отображает результат

#### Force (Сила)

**Активация:** `Conv` + `х²`

**Обработчик:** `_handleForceFunction()`

**Логика:**
1. Получает значение из выражения
2. Определяет единицу по текущему контексту:
   - Если значение > 100, считает ньютонами, конвертирует в фунты
   - Иначе считает фунтами, конвертирует в ньютоны
3. Конвертирует через `UnitConversionService`
4. Отображает результат

**Коэффициент:** 1 LBF = 4.44822 N

### 4.5 Другие функции

#### Cost (Стоимость)

**Активация:**
- Сохранение стоимости единицы: `Store` + `0`
- Вычисление общей стоимости: `Conv` + `0`

**Обработчик:** `_handleCostFunction()`

**Логика:**

**Store + 0:**
1. Получает стоимость единицы из выражения
2. Сохраняет в память с меткой "Cost per unit"
3. Отображает: "COST PER {value}"

**Conv + 0:**
1. Получает количество единиц из выражения
2. Извлекает стоимость единицы из памяти
3. Вычисляет: `total = quantity * costPerUnit`
4. Отображает: "TTL$ {total}"

**Пример:**
```dart
// Store + 0: стоимость = 3.21
// Conv + 0: количество = 12
// Результат: TTL$ 38.52
```

#### Circle (Круг)

**Активация:** Кнопка `Circle`

**Обработчик:** `_handleCircleFunction()`

**Логика:**
1. Получает радиус из выражения
2. Вычисляет:
   - Площадь: `A = π * r²`
   - Окружность: `C = 2πr`
3. Отображает результат

#### Pressure (Давление)

**Активация:** `Conv` + `Circle`

**Обработчик:** `_handlePressureFunction()`

**Логика:**
1. Получает значение давления из выражения
2. Определяет единицу по текущему контексту:
   - Если значение > 1000, считает PSI, конвертирует в Паскали
   - Иначе считает Паскалями, конвертирует в PSI
3. Конвертирует через `UnitConversionService`
4. Отображает результат

**Коэффициент:** 1 PSI = 6894.76 Pa

#### Процент (%)

**Активация:** `Conv` + `Clear`

**Обработчик:** `_handlePercentFunction()`

**Логика:**
1. Если в выражении есть оператор (например, `200 × 50`):
   - Извлекает первое число (200)
   - Извлекает второе число (50)
   - Вычисляет: `result = first * (second / 100)`
2. Иначе:
   - Получает значение из выражения
   - Вычисляет: `result = value / 100` (преобразование в десятичную дробь)
3. Отображает результат

**Пример:**
```dart
// Выражение: 200 × 50, нажатие Conv + Clear
// Результат: 100 (200 × 50% = 100)

// Выражение: 25, нажатие Conv + Clear
// Результат: 0.25 (25% = 0.25)
```

#### DMS ↔ DEG

**Активация:** Кнопка `dms←→deg`

**Обработчик:** `_handleDmsDegConversion()`

**Логика:**
1. Получает значение угла из выражения
2. Определяет формат (DMS или DEG) через `AngleConversionService.detectAngleFormat()`
3. Конвертирует:
   - Если DMS → DEG: `convertDmsToDeg()`
   - Если DEG → DMS: `convertDegToDms()`
4. Отображает результат

**Пример:**
```dart
// Ввод: 45.5042 (DEG)
// Результат: 45°30'15" (DMS)

// Ввод: 45°30'15" (DMS)
// Результат: 45.5042 (DEG)
```

#### π (Пи)

**Активация:** `Conv` + `+`

**Обработчик:** `addConstant('3.14159')`

**Логика:**
1. Добавляет значение π (3.14159) в выражение
2. Отключает режим конвертации
3. Отображает значение

---

## 5. Зависимости между компонентами

### 5.1 Граф зависимостей

```
CalculatorWM
├── CalculatorExpressionService
├── CompositeUnitsService
├── UnitConversionService
├── CalculatorMemoryService
├── SpecialFunctionsService
├── CalculatorDisplayService
├── PipeBendService
│   └── SpecialFunctionsService
├── PipeDataService
├── HydraulicsService
├── PaperlessTapeService (singleton)
├── AngleConversionService
├── ButtonDescriptionsService
├── FittingRadiiService
└── CalculatorPipeFunctionsHandler
    ├── PipeBendService
    ├── PipeDataService
    └── CalculatorDisplayService
```

### 5.2 Порядок инициализации

1. Создание сервисов в `CalculatorScope.create()`
2. Загрузка баз данных:
   - `pipeDataService.loadDatabase()`
   - `fittingRadiiService.loadDatabase()`
3. Создание `CalculatorPipeFunctionsHandler` с зависимостями
4. Создание `CalculatorWM` с всеми сервисами

### 5.3 Взаимодействие компонентов

**Пример: Расчет T.O./Arc**

1. Пользователь выбирает материал и размер → `PipeDataService`
2. Пользователь выбирает тип отвода → `CalculatorPipeFunctionsHandler.currentElbowType`
3. Пользователь вводит Offset и Run → `CalculatorPipeFunctionsHandler` → `PipeBendService` → вычисляется угол
4. Пользователь нажимает Conv + Angle/Slope → `_handleToArcFunction()`
5. Получение угла из `handler.storedAngle`
6. Получение радиусов из `FittingRadiiService.lookupFittingRadius()`
7. Вычисление дуг через `PipeBendService.calculateInnerArc/CenterArc/OuterArc()`
8. Отображение результата через `CalculatorDisplayService`

---

## 6. Примеры использования

### 6.1 Пример: Расчет отвода трубы

```dart
// 1. Выбор материала и размера
pipeDataService.loadDatabase();
final spec = pipeDataService.lookupPipe('STEEL', 4.0);
handler.currentPipeMaterial = 'STEEL';
handler.currentPipeSize = 4.0;
handler.currentPipeSpec = spec;

// 2. Выбор типа отвода
handler.currentElbowType = 'LONG_RADIUS';

// 3. Ввод Offset
handler.handleOffset(
  value: 10.0,
  setResult: (value) => result.value = value,
  setCurrentUnit: (value) => currentUnit.value = value,
  // ...
);

// 4. Ввод Run
handler.handleRun(
  value: 12.0,
  // ...
);
// Автоматически вычисляется TRAV ≈ 15.62" и угол ≈ 39.81°

// 5. Расчет T.O./Arc
final angle = handler.storedAngle; // 39.81°
final radius = fittingRadiiService.lookupFittingRadius(
  material: 'STEEL',
  elbowType: 'LONG_RADIUS',
  pipeSize: 4.0,
);
final iarc = pipeBendService.calculateInnerArc(
  innerRadius: radius!.innerRadius,
  angleDegrees: angle!,
);
final carc = pipeBendService.calculateCenterArc(
  centerRadius: radius.centerRadius,
  angleDegrees: angle,
);
final oarc = pipeBendService.calculateOuterArc(
  outerRadius: radius.outerRadius,
  angleDegrees: angle,
);
// IARC ≈ 2.084", CARC ≈ 3.125", OARC ≈ 4.167"
```

### 6.2 Пример: Гидравлический расчет

```dart
// 1. Выбор трубы
final spec = pipeDataService.lookupPipe('STEEL', 4.0);
// spec.idInch = 3.826"

// 2. Расчет расхода из скорости
final gpm = hydraulicsService.gpmFromVelocity(
  velocityFps: 5.0,
  idInch: spec.idInch,
);
// gpm ≈ 13.47

// 3. Расчет скорости из расхода
final velocity = hydraulicsService.velocityFromGpm(
  gpm: 13.47,
  idInch: spec.idInch,
);
// velocity ≈ 5.0 FPS

// 4. Расчет числа Рейнольдса
final re = hydraulicsService.reynolds(
  velocityFps: 5.0,
  idInch: spec.idInch,
  kinematicViscosity: 1e-6, // м²/с
);
// re ≈ 304,800

// 5. Расчет коэффициента трения
final f = hydraulicsService.swameeJain(
  roughnessInch: 0.001,
  idInch: spec.idInch,
  reynoldsNumber: re,
);
// f ≈ 0.023

// 6. Расчет падения напора
final headLoss = hydraulicsService.darcyWeisbachHeadLoss(
  frictionFactor: f,
  lengthFt: 100.0,
  velocityFps: 5.0,
  idInch: spec.idInch,
);
// headLoss ≈ 11.6 футов
```

### 6.3 Пример: Конвертация единиц

```dart
// Конвертация длины
final meters = conversionService.convert(5, 'feet', 'm');
// meters = 1.524

// Конвертация температуры
final celsius = conversionService.convert(68, 'fahrenheit', 'celsius');
// celsius = 20.0

// Конвертация давления
final psi = conversionService.convert(100000, 'pa', 'psi');
// psi ≈ 14.5
```

### 6.4 Пример: Работа с памятью

```dart
// Сохранение значения
memoryService.storeToMemory('100', '');
// Память: 100

// Добавление к памяти
memoryService.addToMemory(50);
// Память: 150

// Вычитание из памяти
memoryService.subtractFromMemory(30);
// Память: 120

// Извлечение из памяти
final value = memoryService.recallFromMemory();
// value = "120"

// Очистка памяти
memoryService.clearMemory();
```

### 6.5 Пример: Составные единицы

```dart
// Ввод футов
compositeUnitsService.handleFeetConversion(5, '', false);
// waitingForSecondUnit = true

// Ввод дюймов
compositeUnitsService.handleInchConversion(3, true);
// feetValue = 5, inchValue = 3, hasFeetInchInput = true

// Ввод дроби
compositeUnitsService.handleFractionInput('1');
// fractionNumerator = 1
compositeUnitsService.handleFractionInput('2');
// fractionDenominator = 2
// Результат: 5' 3 1/2"

// Вычисление операции
final result = compositeUnitsService.calculateCompositeOperation(
  5, 3, 1, 2,  // 5' 3 1/2"
  2, 6, 0, 1,  // 2' 6"
  'add',
);
// result = {'feet': 8.0, 'inches': 1.5, 'numerator': 0.0, 'denominator': 1.0}
```

---

## Приложение A: Формулы

### A.1 Тригонометрия

- **sin(α)** = противоположная сторона / гипотенуза
- **cos(α)** = прилежащая сторона / гипотенуза
- **tan(α)** = противоположная сторона / прилежащая сторона
- **asin(x)** = угол, синус которого равен x
- **acos(x)** = угол, косинус которого равен x
- **atan(x)** = угол, тангенс которого равен x

### A.2 Отводы труб

- **TRAV** = √(RUN² + OFST²)
- **RUN** = √(TRAV² - OFST²)
- **OFST** = √(TRAV² - RUN²)
- **Угол** = atan(OFST / RUN)
- **CUT** = TRAV - TO - GAP
- **IARC** = innerRadius * angle_rad
- **CARC** = centerRadius * angle_rad
- **OARC** = outerRadius * angle_rad

### A.3 Гидравлика

- **Q_gpm** = V_fps * A_in2 * 448.831
- **V_fps** = Q_gpm / (A_in2 * 448.831)
- **A_in2** = π * (ID/2)²
- **Re** = (V * D) / ν
- **f** = 0.25 / (log₁₀((e/(3.7D)) + (5.74/Re^0.9)))²
- **h_f** = f * (L/D) * (V² / (2g))

### A.4 Геометрия

- **Площадь круга:** A = π * r²
- **Окружность:** C = 2πr
- **Длина дуги:** L = r * angle_rad
- **Площадь сектора:** A = 0.5 * r² * angle_rad

---

## Приложение B: Константы

- **π** = 3.141592653589793
- **e** = 2.718281828459045
- **g** (ускорение свободного падения) = 32.174 ft/s²
- **1 ft** = 0.3048 m
- **1 in** = 0.0254 m
- **1 gal (US)** = 3.785411784 L
- **1 lb** = 0.45359237 kg
- **1 PSI** = 6894.76 Pa
- **1 LBF** = 4.44822 N

---

## Приложение C: Структуры данных

### C.1 PipeSpec

```dart
class PipeSpec {
  final double nominalInch;      // Номинальный размер
  final double odInch;           // Внешний диаметр
  final double idInch;           // Внутренний диаметр
  final double thkInch;          // Толщина стенки
  final double poundPerFoot;     // Вес на фут
  final double areaSqInch;       // Площадь внутреннего сечения
}
```

### C.2 FittingRadius

```dart
class FittingRadius {
  final double innerRadius;      // Внутренний радиус
  final double centerRadius;     // Центральный радиус
  final double outerRadius;      // Внешний радиус
}
```

---

## Заключение

Этот документ описывает все функции, сервисы и API калькулятора Pipe Trades Pro. Используйте его как справочник при разработке новых функций или модификации существующих.

**Важные принципы:**
1. Все сервисы должны быть инжектированы через `CalculatorScope`
2. Бизнес-логика должна находиться в сервисах, а не в UI
3. Обработчики функций должны использовать сервисы для вычислений
4. Все вычисления должны проходить через соответствующие сервисы
5. Форматирование результатов должно проходить через `CalculatorDisplayService`

**Для обновления документа:**
- При добавлении новой функции обновите соответствующий раздел
- При изменении API сервиса обновите описание методов
- При добавлении новой формулы обновите Приложение A

---

**Версия документа:** 1.0  
**Последнее обновление:** 2024

