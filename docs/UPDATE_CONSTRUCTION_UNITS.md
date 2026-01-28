# Инструкция по обновлению строительных расчетов для использования MeasurementSettingsService

## Обзор

Все строительные расчеты должны использовать `MeasurementSettingsService` для выбора единиц измерения по умолчанию на основе сохраненной системы единиц.

## Паттерн обновления

### 1. Обновление Model файлов

Для каждого `*_model.dart` файла:

1. **Добавить импорты:**
```dart
import 'package:calc/features/app/domain/services/measurement_settings_service.dart';
import 'package:calc/persistence/storage/measurement_settings_storage.dart';
```

2. **Добавить поле:**
```dart
/// Сервис настроек единиц измерения
final MeasurementSettingsService measurementSettingsService;
```

3. **Обновить конструктор:**
```dart
/// {@macro construction_xxx_model.class}
ConstructionXxxModel({
  super.errorHandler,
  MeasurementSettingsService? measurementSettingsService,
}) : measurementSettingsService = measurementSettingsService ??
          MeasurementSettingsService(MeasurementSettingsStorage()) {
  // ... остальной код конструктора
}
```

### 2. Обновление WM файлов

Для каждого `*_wm.dart` файла:

1. **Добавить импорты:**
```dart
import 'package:calc/features/calculations/domain/services/measurement_unit_helper.dart';
```

2. **Заменить `initWidgetModel`:**
```dart
@override
void initWidgetModel() {
  super.initWidgetModel();
  loadMeasurementSettings();
}

/// Загрузить настройки единиц измерения
void loadMeasurementSettings() async {
  try {
    final system = await model.measurementSettingsService.getCurrentMeasurementSystem();
    debugPrint('ConstructionXxxWM: загружена система единиц: ${system.name}');
    
    // Устанавливаем единицы по умолчанию на основе системы
    if (lengthUnits.isNotEmpty) {
      final defaultLengthUnit = MeasurementUnitHelper.getDefaultLengthUnit(system);
      lengthUnit.value = lengthUnits.firstWhere(
        (u) => u.id == defaultLengthUnit.id,
        orElse: () => lengthUnits.first,
      );
    }
    if (areaUnits.isNotEmpty) {
      final defaultAreaUnit = MeasurementUnitHelper.getDefaultAreaUnit(system);
      areaUnit.value = areaUnits.firstWhere(
        (u) => u.id == defaultAreaUnit.id,
        orElse: () => areaUnits.first,
      );
    }
    // Для volumeUnits используйте getDefaultVolumeUnit
  } catch (e) {
    debugPrint('ConstructionXxxWM: ошибка загрузки настроек: $e');
    // В случае ошибки используем метрическую систему по умолчанию
    if (lengthUnits.isNotEmpty) {
      lengthUnit.value = lengthUnits.firstWhere(
        (u) => u.id == 'm',
        orElse: () => lengthUnits.first,
      );
    }
    if (areaUnits.isNotEmpty) {
      areaUnit.value = areaUnits.firstWhere(
        (u) => u.id == 'm2',
        orElse: () => areaUnits.first,
      );
    }
  }
}
```

## Файлы для обновления

### Модели (Model):
- [x] construction_rectangle_area_model.dart
- [x] construction_triangle_area_model.dart
- [x] construction_volume_box_model.dart
- [ ] construction_slope_percent_model.dart
- [ ] construction_elevation_model.dart
- [ ] construction_trapezoid_area_model.dart
- [ ] construction_volume_cylinder_model.dart
- [ ] construction_rafter_length_model.dart
- [ ] construction_roof_area_single_model.dart
- [ ] construction_roof_area_double_model.dart
- [ ] construction_concrete_foundation_model.dart
- [ ] construction_brick_count_model.dart
- [ ] construction_cement_bags_model.dart

### WidgetModel (WM):
- [x] construction_rectangle_area_wm.dart
- [x] construction_triangle_area_wm.dart
- [x] construction_volume_box_wm.dart
- [ ] construction_slope_percent_wm.dart
- [ ] construction_elevation_wm.dart
- [ ] construction_trapezoid_area_wm.dart
- [ ] construction_volume_cylinder_wm.dart
- [ ] construction_rafter_length_wm.dart
- [ ] construction_roof_area_single_wm.dart
- [ ] construction_roof_area_double_wm.dart
- [ ] construction_concrete_foundation_wm.dart
- [ ] construction_brick_count_wm.dart
- [ ] construction_cement_bags_wm.dart

## Примечания

- Для расчетов только с длиной (slope_percent, elevation, rafter_length) используйте только `getDefaultLengthUnit`
- Для расчетов с площадью используйте `getDefaultLengthUnit` и `getDefaultAreaUnit`
- Для расчетов с объемом используйте `getDefaultLengthUnit` и `getDefaultVolumeUnit`
- Для расчетов без единиц (cement_bags) обновление не требуется

