# HVAC Report System

## Структура

```
core/hvac/report/
 ├─ hvac_report_data.dart      # DTO для отчёта
 ├─ hvac_report_builder.dart   # Сборщик данных
 └─ fan_comparison_item.dart   # Элемент сравнения

features/calculations/presentation/screens/hvac/export/pdf/
 ├─ hvac_pdf_exporter.dart     # Экспортёр PDF
 ├─ charts_to_image.dart       # Конвертация графиков
 └─ working_point_painter_for_pdf.dart # Painter для PDF
```

## Принципы

### 1. PDF не знает про UI
PDF получает готовый DTO (`HVACReportData`) и просто рендерит его.

### 2. PDF не считает
Все расчёты выполняются в `HVACReportBuilder`, PDF только отображает результаты.

### 3. Единый источник данных
Один DTO используется и в UI, и в PDF.

### 4. Переиспользование графиков
Один и тот же график используется для:
- экрана
- PDF
- экспорта

## Использование

### 1. Сборка данных отчёта

```dart
final reportData = HVACReportBuilder.build(
  projectName: 'Проект вентиляции',
  airFlow: 1.2,
  pressureLoss: 800,
  systemCurve: systemCurve,
  selectedFan: selectedFan,
  comparison: comparisonList,
);
```

### 2. Экспорт в PDF

```dart
final pdfBytes = await HVACPdfExporter.export(reportData);
```

### 3. Сохранение или отправка

```dart
// Сохранение в файл
final file = File('report.pdf');
await file.writeAsBytes(pdfBytes);

// Или отправка через share
await Share.shareXFiles([XFile(file.path)]);
```

## Структура PDF отчёта

1. **Титульный лист**
   - Название проекта
   - Дата расчёта
   - Версия

2. **Исходные данные**
   - Расход воздуха
   - Потери давления
   - Коэффициент системы

3. **Результаты расчёта**
   - Рабочая точка
   - Требуемая мощность

4. **График**
   - Кривая вентилятора
   - Кривая системы
   - Рабочая точка

5. **Подбор оборудования**
   - Выбранный вентилятор
   - Таблица сравнения

## Архитектурные правила

- ❌ PDF не знает про UI
- ❌ PDF не считает
- ❌ Не дублировать графики
- ✅ PDF = рендер данных
- ✅ Единый DTO для UI и PDF
- ✅ Переиспользование painter'ов

