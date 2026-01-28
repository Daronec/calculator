# HVAC Система

## Структура

```
core/hvac/
 ├─ equipment/          # Оборудование
 │  ├─ fan.dart         # Модель вентилятора
 │  ├─ fan_curve.dart   # Характеристическая кривая
 │  ├─ fan_catalog.dart # Каталог вентиляторов
 │  ├─ fan_selector.dart # Подбор вентиляторов
 │  ├─ fan_selection_request.dart
 │  ├─ fan_selection_result.dart
 │  └─ working_point_data.dart
 │
 ├─ duct_section.dart   # Участок воздуховода
 ├─ duct_network.dart   # Сеть воздуховодов
 ├─ local_resistance.dart # Местное сопротивление
 ├─ air_properties.dart # Свойства воздуха
 ├─ system_curve.dart   # Кривая системы
 ├─ system_curve_calculator.dart # Калькулятор кривой системы
 ├─ working_point.dart   # Рабочая точка
 └─ working_point_solver.dart # Решатель рабочей точки

calculators/hvac/
 ├─ air_flow_calculator.dart
 ├─ fan_selection_calculator.dart
 ├─ duct_section_calculator.dart
 └─ duct_network_calculator.dart
```

## Принципы

### 1. Данные отдельно от логики
- `DuctSection`, `Fan`, `FanCurve`, `SystemCurve` — это данные
- `DuctSectionCalculator`, `FanSelector`, `WorkingPointSolver` — это логика

### 2. Композиция калькуляторов
- `DuctNetworkCalculator` → потери давления
- `SystemCurveCalculator` → кривая системы
- `WorkingPointSolver` → рабочая точка
- `FanSelectionCalculator` → подбор вентилятора
- Pipeline: сеть → потери → кривая системы → рабочая точка → подбор

### 3. UI только визуализирует
- `FanCatalogScreen` — показывает результаты `FanSelector`
- `WorkingPointChart` — рисует кривую вентилятора, кривую системы и рабочую точку
- Никаких расчётов в UI

## Кривая системы (System Curve)

Кривая системы описывает зависимость потерь давления от расхода:
```
ΔP_sys(Q) = K · Q²
```

где:
- Q — расход воздуха (м³/с)
- ΔP — потери давления (Па)
- K — коэффициент системы

### Получение кривой системы

Из расчёта сети воздуховодов получаем точку (Q, ΔP), затем:
```dart
final systemCurve = SystemCurveCalculator.fromPoint(
  flow: Q,
  pressure: ΔP,
);
```

### Рабочая точка

Рабочая точка — это пересечение кривой вентилятора и кривой системы:
```dart
final workingPoint = WorkingPointSolver.solve(
  fanCurve: fan.pressureCurve,
  systemCurve: systemCurve,
);
```

## Пример использования

### Полный цикл

```dart
// 1. Расчёт сети
final networkCalc = DuctNetworkCalculator(network);
final results = networkCalc.calculate({...});
final ΔP = results.first.value.inBase;

// 2. Кривая системы
final systemCurve = SystemCurveCalculator.fromPoint(
  flow: Q,
  pressure: ΔP,
);

// 3. Подбор вентилятора
final request = FanSelectionRequest(Q, ΔP);
final results = FanSelector.select(catalog, request);

// 4. Рабочая точка
final workingPoint = WorkingPointSolver.solve(
  fanCurve: fan.pressureCurve,
  systemCurve: systemCurve,
);

// 5. График
final chartData = WorkingPointData(
  fan: fan,
  systemCurve: systemCurve,
  workingPoint: workingPoint,
);
```

## Архитектурные правила

- ❌ Не хранить сеть в UI
- ❌ Не делать TreeWidget с логикой
- ❌ Не мешать подбор вентилятора и сеть
- ❌ Не тащить UnitValue внутрь мелкой математики
- ❌ Не строить system curve из UI
- ❌ Не считать пересечение в Painter
- ✅ Сеть = данные
- ✅ Расчёт = calculators
- ✅ Результат = UnitValue
- ✅ Каталог = данные + FanSelector
- ✅ System curve = данные + calculator
- ✅ Рабочая точка = solver в core
