# Project Mode

## Структура

```
core/project/
 ├─ project.dart                    # Модель проекта
 ├─ system.dart                     # Модель инженерной системы
 ├─ system_type.dart                # Тип системы (enum)
 ├─ calculation_entry.dart          # Запись расчёта
 ├─ calculation_snapshot.dart      # Снимок расчёта
 ├─ calculation_snapshot_builder.dart # Сборщик снимков
 ├─ calculation_restorer.dart       # Восстановитель расчётов
 ├─ project_repository.dart         # Репозиторий проектов
 └─ report/
     ├─ project_report_data.dart
     ├─ system_report_data.dart
     ├─ calculation_report_data.dart
     └─ project_report_builder.dart
```

## Принципы

### 1. Project Mode не добавляет логику расчёта
Project mode только организует уже готовые калькуляторы:
- Все `Calculator`, `SystemCurve`, `FanSelection` уже готовы
- Project mode = контейнер + связи

### 2. Хранение в базовых единицах
Все значения сохраняются в базовых единицах (SI):
- Легко восстановить в любых единицах
- Не зависит от версии UI
- Детерминированное восстановление

### 3. Восстановление через CalculatorRegistry
При открытии расчёта:
- Берётся `calculatorId` из записи
- Из `CalculatorRegistry` достаётся Calculator
- Runner открывается с предзаполненными данными

## Использование

### Сохранение расчёта

```dart
// После выполнения расчёта в CalculatorRunner
final snapshot = CalculationSnapshotBuilder.build(
  calculator: calculator,
  input: input,
  results: results,
);

final entry = CalculationEntry(
  id: generateId(),
  calculatorId: calculatorId,
  snapshot: snapshot,
  createdAt: DateTime.now(),
);

// Сохранить в систему
system.calculations.add(entry);
```

### Восстановление расчёта

```dart
// Восстановить входные данные
final input = CalculationRestorer.restoreInput(entry);

// Открыть Runner с предзаполненными данными
context.router.push(
  CalculatorRunnerRoute(
    calculator: calculator,
    initialInput: input,
  ),
);
```

### Создание Project PDF

```dart
final reportData = ProjectReportBuilder.build(project);
final pdfBytes = await ProjectPdfExporter.export(reportData);
```

## Архитектурные правила

- ❌ Не хранить UI state
- ❌ Не копировать формулы
- ❌ Не сериализовать Calculator
- ❌ Не зависеть от экранов
- ✅ Хранить snapshot в базовых единицах
- ✅ Использовать calculatorId для восстановления
- ✅ PDF = композиция snapshot'ов

