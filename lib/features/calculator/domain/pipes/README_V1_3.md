# v1.3 — Pipe & Fittings Catalog

## 🎯 Цель

Убрать ручной ввод инженерных констант и заменить его на стандартизированные каталоги труб и фитингов.

## 📁 Структура файлов

### Модели данных

- `pipe_spec_v1_3.dart` — спецификация трубы с автоматическим определением roughness
- `fitting_spec.dart` — спецификация фитинга с K-factor
- `pipe_catalog_v1_3.dart` — расширенный каталог труб (обёртка над существующим PipeCatalog)
- `fittings_catalog.dart` — каталог фитингов

### Данные

- `fittings_catalog_data.dart` — стандартные данные фитингов (const)

## 🔧 Использование

### Получение данных трубы

```dart
final pipeCatalog = PipeCatalogV1_3(baseCatalog);

final pipe = pipeCatalog.find(
  material: PipeMaterial.steel,
  nominalInch: 2.0,
);

// pipe.innerDiameter_m — внутренний диаметр в метрах
// pipe.outerDiameter_m — внешний диаметр в метрах
// pipe.roughness_m — шероховатость (автоматически по материалу)
```

### Получение данных фитинга

```dart
final fitting = fittingsCatalog.find(
  type: FittingType.elbow90,
  variant: FittingVariant.longRadius,
);

// Преобразование в LocalLoss для Engine
final localLoss = fitting.toLocalLoss();
```

### Интеграция с CalculatorEngine

```dart
// 1. Выбираем трубу
final pipe = pipeCatalog.find(material: PipeMaterial.steel, nominalInch: 2.0);

// 2. Выбираем фитинги
final fittings = [
  fittingsCatalog.find(type: FittingType.elbow90, variant: FittingVariant.longRadius),
  fittingsCatalog.find(type: FittingType.valveBall, variant: FittingVariant.open),
];

// 3. Преобразуем в LocalLoss и суммируем K
final losses = fittings.map((f) => f.toLocalLoss()).toList();
final kSum = losses.fold(0.0, (sum, loss) => sum + loss.k);

// 4. Выполняем расчёт
final result = engine.calculate(
  CalculationInput(
    type: CalculationType.pressureLoss,
    valueSI: 0.0,
    params: {
      'length_m': 10.0,
      'diameter_m': pipe.innerDiameter_m,
      'roughness_m': pipe.roughness_m, // Из каталога
      'velocity_ms': 1.0,
      'density_kgm3': 1000.0,
      'kinematicViscosity_m2s': 1e-6,
      'k_sum': kSum, // Из каталога
    },
  ),
);
```

## ✅ Архитектурные принципы

1. **Каталоги — чистые данные** (lookup, без бизнес-логики)
2. **Roughness определяется по материалу** (автоматически)
3. **K-factors хранятся в каталоге** (не вычисляются)
4. **Engine не знает про каталоги** (получает готовые значения)

## 🧪 Тесты

- `test/domain/pipes/pipe_catalog_v1_3_test.dart` — unit-тесты каталога труб
- `test/domain/fittings/fittings_catalog_test.dart` — unit-тесты каталога фитингов
- `test/integration/hydraulics_with_catalog_test.dart` — интеграционные тесты с Engine

## 📌 Следующие шаги

1. Интеграция с WM (выбор трубы/фитингов в UI)
2. Расширение каталога (больше материалов и размеров)
3. Загрузка из JSON (вместо const)
