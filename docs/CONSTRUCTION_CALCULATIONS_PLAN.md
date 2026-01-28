# План реализации строительных расчетов для вкладки "Расчеты"

**Дата создания:** 2024  
**Версия:** 1.0  
**Статус:** План

---

## Содержание

1. [Обзор](#1-обзор)
2. [Архитектура решения](#2-архитектура-решения)
3. [Этапы реализации](#3-этапы-реализации)
4. [Детальная структура файлов](#4-детальная-структура-файлов)
5. [Список расчетов](#5-список-расчетов)
6. [API и интерфейсы](#6-api-и-интерфейсы)
7. [Тестирование](#7-тестирование)

---

## 1. Обзор

### 1.1 Цель
Реализовать набор строительных расчетов для вкладки "Расчеты" в приложении калькулятора.

### 1.2 Выбранные расчеты

#### Приоритет 1 (быстрая реализация)
1. **Площадь прямоугольника** - `A = длина × ширина`
2. **Площадь треугольника** - `A = 0.5 × основание × высота`
3. **Объем параллелепипеда** - `V = длина × ширина × высота`
4. **Уклон в процентах** - `уклон = (подъем / горизонтальное_расстояние) × 100`
5. **Расчет превышений** - `превышение = уклон × расстояние`

#### Приоритет 2 (средняя сложность)
6. **Площадь трапеции** - `A = 0.5 × (a + b) × высота`
7. **Объем цилиндра** - `V = π × r² × высота`
8. **Расчет длины стропил** - `L = √(ширина² + высота²)` или через угол
9. **Площадь кровли (односкатная)** - `A = длина × ширина / cos(угол)`
10. **Расчет бетона для фундамента** - `V = длина × ширина × высота`

#### Приоритет 3 (требует дополнительной логики)
11. **Расчет количества кирпича/блоков** - с учетом проемов и запаса
12. **Расчет количества мешков цемента** - с коэффициентами
13. **Площадь кровли (двускатная)** - `A = 2 × (длина × ширина / cos(угол))`

---

## 2. Архитектура решения

### 2.1 Структура проекта

```
lib/features/calculations/
├── domain/
│   ├── entities/
│   │   ├── calculation_category.dart (обновить - добавить construction)
│   │   ├── calculation_subcategory.dart (обновить - добавить строительные)
│   │   └── construction_calculation_type.dart (новый - типы расчетов)
│   └── services/
│       └── construction_service.dart (новый - сервис расчетов)
│
└── presentation/
    └── screens/
        ├── construction_rectangle_area/ (новый)
        ├── construction_triangle_area/ (новый)
        ├── construction_volume_box/ (новый)
        ├── construction_slope_percent/ (новый)
        ├── construction_elevation/ (новый)
        ├── construction_trapezoid_area/ (новый)
        ├── construction_cylinder_volume/ (новый)
        ├── construction_rafter_length/ (новый)
        ├── construction_roof_area_single/ (новый)
        ├── construction_concrete_foundation/ (новый)
        ├── construction_brick_count/ (новый)
        ├── construction_cement_bags/ (новый)
        └── construction_roof_area_double/ (новый)
```

### 2.2 Зависимости

- **SpecialFunctionsService** - для тригонометрии и геометрии
- **UnitConversionService** - для конвертации единиц
- **Elementary** - для архитектуры (Model, WidgetModel, Screen)

### 2.3 Паттерны

- **Clean Architecture** - разделение на domain/presentation
- **Elementary** - WidgetModel паттерн
- **ValueNotifier** - для реактивного состояния
- **Dependency Injection** - через factory функции

---

## 3. Этапы реализации

### Этап 1: Подготовка инфраструктуры (1-2 дня)

#### 1.1 Обновление доменных сущностей
- [ ] Добавить `CalculationCategory.construction` в `calculation_category.dart`
- [ ] Добавить подкатегории строительных расчетов в `calculation_subcategory.dart`
- [ ] Обновить метод `getSubcategoriesForCategory()` для категории construction

#### 1.2 Создание сервиса расчетов
- [ ] Создать интерфейс `IConstructionService`
- [ ] Создать реализацию `ConstructionService`
- [ ] Добавить методы для всех расчетов приоритета 1
- [ ] Интегрировать с `SpecialFunctionsService`

#### 1.3 Обновление роутера
- [ ] Добавить case'ы для новых подкатегорий в `calculation_screen.dart`
- [ ] Создать заглушки экранов для всех расчетов

### Этап 2: Реализация расчетов приоритета 1 (2-3 дня)

#### 2.1 Площадь прямоугольника
- [ ] Создать `construction_rectangle_area_screen.dart`
- [ ] Создать `construction_rectangle_area_wm.dart`
- [ ] Создать `construction_rectangle_area_model.dart`
- [ ] Добавить метод в `ConstructionService`
- [ ] Добавить локализацию

#### 2.2 Площадь треугольника
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис
- [ ] Добавить локализацию

#### 2.3 Объем параллелепипеда
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис
- [ ] Добавить локализацию

#### 2.4 Уклон в процентах
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис (расширить `SpecialFunctionsService` или создать новый)
- [ ] Добавить локализацию

#### 2.5 Расчет превышений
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис
- [ ] Добавить локализацию

### Этап 3: Реализация расчетов приоритета 2 (2-3 дня)

#### 3.1 Площадь трапеции
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис

#### 3.2 Объем цилиндра
- [ ] Создать экран, WM и модель
- [ ] Использовать существующий метод из `SpecialFunctionsService` или расширить

#### 3.3 Расчет длины стропил
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис (использовать тригонометрию)

#### 3.4 Площадь кровли (односкатная)
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис

#### 3.5 Расчет бетона для фундамента
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис

### Этап 4: Реализация расчетов приоритета 3 (2-3 дня)

#### 4.1 Расчет количества кирпича/блоков
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис с логикой учета проемов
- [ ] Добавить настройки запаса материала

#### 4.2 Расчет количества мешков цемента
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис с коэффициентами
- [ ] Добавить справочные данные по маркам цемента

#### 4.3 Площадь кровли (двускатная)
- [ ] Создать экран, WM и модель
- [ ] Добавить метод в сервис

### Этап 5: Тестирование и доработка (1-2 дня)

#### 5.1 Юнит-тесты
- [ ] Тесты для `ConstructionService`
- [ ] Тесты для моделей расчетов
- [ ] Тесты для конвертации единиц

#### 5.2 Интеграционные тесты
- [ ] Тесты экранов расчетов
- [ ] Тесты навигации

#### 5.3 Ручное тестирование
- [ ] Проверка всех расчетов на реальных данных
- [ ] Проверка UI/UX
- [ ] Проверка обработки ошибок

---

## 4. Детальная структура файлов

### 4.1 Domain Layer

#### `lib/features/calculations/domain/services/construction_service.dart`

```dart
/// Интерфейс сервиса строительных расчетов
abstract interface class IConstructionService {
  /// Площадь прямоугольника
  double rectangleArea(double length, double width);
  
  /// Площадь треугольника
  double triangleArea(double base, double height);
  
  /// Объем параллелепипеда
  double boxVolume(double length, double width, double height);
  
  /// Уклон в процентах
  double slopePercent(double rise, double run);
  
  /// Уклон в градусах
  double slopeDegrees(double rise, double run);
  
  /// Превышение по уклону
  double elevationFromSlope(double slopePercent, double distance);
  
  /// Расстояние по превышению и уклону
  double distanceFromElevation(double elevation, double slopePercent);
  
  /// Площадь трапеции
  double trapezoidArea(double base1, double base2, double height);
  
  /// Объем цилиндра
  double cylinderVolume(double radius, double height);
  
  /// Длина стропила (по ширине и высоте)
  double rafterLengthFromDimensions(double width, double height);
  
  /// Длина стропила (по ширине и углу)
  double rafterLengthFromAngle(double width, double angleDegrees);
  
  /// Площадь односкатной кровли
  double roofAreaSingle(double length, double width, double angleDegrees);
  
  /// Площадь двускатной кровли
  double roofAreaDouble(double length, double width, double angleDegrees);
  
  /// Объем бетона для фундамента
  double concreteVolumeFoundation(double length, double width, double height);
  
  /// Количество кирпичей/блоков
  double brickCount({
    required double wallArea,
    required double openingArea,
    required double brickArea,
    required double wasteFactor, // коэффициент запаса (обычно 1.05-1.10)
  });
  
  /// Количество мешков цемента
  double cementBagsCount({
    required double concreteVolume, // в кубометрах
    required double cementPerCubicMeter, // кг цемента на м³
    required double bagWeight, // вес мешка в кг
  });
}
```

#### `lib/features/calculations/domain/entities/calculation_category.dart`

```dart
enum CalculationCategory {
  // ... существующие категории
  construction('Строительство', '🏗️', 'Строительные расчеты для частного дома'),
}
```

#### `lib/features/calculations/domain/entities/calculation_subcategory.dart`

```dart
enum CalculationSubcategory {
  // ... существующие подкатегории
  
  // Строительные расчеты - Геометрия
  constructionRectangleArea('Площадь прямоугольника', '📐'),
  constructionTriangleArea('Площадь треугольника', '📐'),
  constructionTrapezoidArea('Площадь трапеции', '📐'),
  
  // Строительные расчеты - Объемы
  constructionVolumeBox('Объем параллелепипеда', '📦'),
  constructionVolumeCylinder('Объем цилиндра', '📦'),
  
  // Строительные расчеты - Уклоны и уровни
  constructionSlopePercent('Уклон в процентах', '📊'),
  constructionElevation('Расчет превышений', '📏'),
  
  // Строительные расчеты - Кровля
  constructionRafterLength('Длина стропил', '🏠'),
  constructionRoofAreaSingle('Площадь кровли (односкатная)', '🏠'),
  constructionRoofAreaDouble('Площадь кровли (двускатная)', '🏠'),
  
  // Строительные расчеты - Материалы
  constructionConcreteFoundation('Бетон для фундамента', '🏗️'),
  constructionBrickCount('Количество кирпича/блоков', '🧱'),
  constructionCementBags('Количество мешков цемента', '🏗️'),
  
  // ... остальные подкатегории
}
```

### 4.2 Presentation Layer

#### Структура экрана расчета (пример для площади прямоугольника)

```
lib/features/calculations/presentation/screens/construction_rectangle_area/
├── construction_rectangle_area_screen.dart
├── construction_rectangle_area_wm.dart
└── construction_rectangle_area_model.dart
```

#### Пример структуры экрана

**`construction_rectangle_area_screen.dart`**
- Поля ввода: длина, ширина
- Выбор единиц измерения (м, см, футы, дюймы)
- Кнопка "Рассчитать"
- Отображение результата с единицами
- Формула расчета

**`construction_rectangle_area_wm.dart`**
- Управление состоянием полей ввода
- Управление выбором единиц
- Вызов метода расчета из модели
- Обработка ошибок

**`construction_rectangle_area_model.dart`**
- Вызов метода из `ConstructionService`
- Конвертация единиц через `UnitConversionService`
- Форматирование результата

---

## 5. Список расчетов

### 5.1 Приоритет 1

#### 1. Площадь прямоугольника
- **Формула:** `A = длина × ширина`
- **Входные данные:** длина, ширина
- **Единицы:** м, см, футы, дюймы
- **Выходные данные:** площадь (м², см², фут², дюйм²)

#### 2. Площадь треугольника
- **Формула:** `A = 0.5 × основание × высота`
- **Входные данные:** основание, высота
- **Единицы:** м, см, футы, дюймы
- **Выходные данные:** площадь

#### 3. Объем параллелепипеда
- **Формула:** `V = длина × ширина × высота`
- **Входные данные:** длина, ширина, высота
- **Единицы:** м, см, футы, дюймы
- **Выходные данные:** объем (м³, см³, фут³, дюйм³)

#### 4. Уклон в процентах
- **Формула:** `уклон = (подъем / горизонтальное_расстояние) × 100`
- **Входные данные:** подъем, горизонтальное расстояние
- **Единицы:** м, см, футы, дюймы
- **Выходные данные:** уклон (%), угол (градусы)

#### 5. Расчет превышений
- **Формула:** `превышение = уклон × расстояние / 100`
- **Входные данные:** уклон (%), расстояние
- **Единицы:** м, см, футы, дюймы
- **Выходные данные:** превышение

### 5.2 Приоритет 2

#### 6. Площадь трапеции
- **Формула:** `A = 0.5 × (a + b) × высота`
- **Входные данные:** основание1, основание2, высота

#### 7. Объем цилиндра
- **Формула:** `V = π × r² × высота`
- **Входные данные:** радиус, высота

#### 8. Расчет длины стропил
- **Формула:** `L = √(ширина² + высота²)` или `L = ширина / cos(угол)`
- **Входные данные:** ширина, высота (или ширина, угол)

#### 9. Площадь кровли (односкатная)
- **Формула:** `A = длина × ширина / cos(угол)`
- **Входные данные:** длина, ширина, угол наклона

#### 10. Расчет бетона для фундамента
- **Формула:** `V = длина × ширина × высота`
- **Входные данные:** длина, ширина, высота
- **Дополнительно:** можно добавить расчет количества мешков цемента

### 5.3 Приоритет 3

#### 11. Расчет количества кирпича/блоков
- **Формула:** `количество = (площадь_стены - площадь_проемов) / площадь_одного_блока × (1 + запас)`
- **Входные данные:** площадь стены, площадь проемов, размер блока, коэффициент запаса

#### 12. Расчет количества мешков цемента
- **Формула:** `мешки = (объем_бетона × кг_цемента_на_м³) / вес_мешка`
- **Входные данные:** объем бетона, марка цемента, вес мешка

#### 13. Площадь кровли (двускатная)
- **Формула:** `A = 2 × (длина × ширина / cos(угол))`
- **Входные данные:** длина, ширина, угол наклона

---

## 6. API и интерфейсы

### 6.1 ConstructionService

```dart
/// Сервис строительных расчетов
final class ConstructionService implements IConstructionService {
  final ISpecialFunctionsService _functionsService;
  final IUnitConversionService _conversionService;
  
  ConstructionService({
    required ISpecialFunctionsService functionsService,
    required IUnitConversionService conversionService,
  })  : _functionsService = functionsService,
        _conversionService = conversionService;
  
  @override
  double rectangleArea(double length, double width) {
    return length * width;
  }
  
  @override
  double triangleArea(double base, double height) {
    return 0.5 * base * height;
  }
  
  @override
  double boxVolume(double length, double width, double height) {
    return length * width * height;
  }
  
  @override
  double slopePercent(double rise, double run) {
    if (run == 0) throw Exception('Горизонтальное расстояние не может быть нулевым');
    return (rise / run) * 100;
  }
  
  @override
  double slopeDegrees(double rise, double run) {
    return _functionsService.angleSlope(rise, run);
  }
  
  @override
  double elevationFromSlope(double slopePercent, double distance) {
    return (slopePercent / 100) * distance;
  }
  
  @override
  double distanceFromElevation(double elevation, double slopePercent) {
    if (slopePercent == 0) throw Exception('Уклон не может быть нулевым');
    return elevation / (slopePercent / 100);
  }
  
  // ... остальные методы
}
```

### 6.2 Пример WidgetModel

```dart
final class ConstructionRectangleAreaWM
    extends BaseWidgetModel<ConstructionRectangleAreaScreen, ConstructionRectangleAreaModel>
    implements IConstructionRectangleAreaWM {
  
  @override
  late final TextEditingController lengthController = TextEditingController();
  
  @override
  late final TextEditingController widthController = TextEditingController();
  
  @override
  late final ValueNotifier<String?> lengthUnit = ValueNotifier<String?>('м');
  
  @override
  late final ValueNotifier<String?> widthUnit = ValueNotifier<String?>('м');
  
  @override
  late final ValueNotifier<double?> result = ValueNotifier<double?>(null);
  
  @override
  void calculate() {
    try {
      final length = double.parse(lengthController.text);
      final width = double.parse(widthController.text);
      
      // Конвертируем в метры для расчета
      final lengthM = _convertToMeters(length, lengthUnit.value!);
      final widthM = _convertToMeters(width, widthUnit.value!);
      
      // Рассчитываем площадь
      final areaM2 = model.calculateArea(lengthM, widthM);
      
      result.value = areaM2;
    } catch (e) {
      result.value = null;
      snackController.showError('Ошибка расчета: $e');
    }
  }
  
  double _convertToMeters(double value, String unit) {
    // Используем UnitConversionService
    return _conversionService.convert(value, unit, 'm');
  }
}
```

---

## 7. Тестирование

### 7.1 Юнит-тесты для ConstructionService

```dart
void main() {
  group('ConstructionService', () {
    late ConstructionService service;
    
    setUp(() {
      service = ConstructionService(
        functionsService: SpecialFunctionsService(),
        conversionService: UnitConversionService(),
      );
    });
    
    test('rectangleArea - вычисляет площадь прямоугольника', () {
      expect(service.rectangleArea(5, 3), 15.0);
      expect(service.rectangleArea(10, 2.5), 25.0);
    });
    
    test('triangleArea - вычисляет площадь треугольника', () {
      expect(service.triangleArea(10, 5), 25.0);
    });
    
    test('slopePercent - вычисляет уклон в процентах', () {
      expect(service.slopePercent(1, 10), 10.0);
      expect(service.slopePercent(2, 10), 20.0);
    });
    
    // ... остальные тесты
  });
}
```

### 7.2 Виджет-тесты для экранов

```dart
void main() {
  group('ConstructionRectangleAreaScreen', () {
    testWidgets('отображает поля ввода и результат', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ConstructionRectangleAreaScreen(),
        ),
      );
      
      expect(find.text('Длина'), findsOneWidget);
      expect(find.text('Ширина'), findsOneWidget);
      
      // Вводим значения
      await tester.enterText(find.byType(TextField).first, '5');
      await tester.enterText(find.byType(TextField).last, '3');
      
      // Нажимаем кнопку расчета
      await tester.tap(find.text('Рассчитать'));
      await tester.pump();
      
      // Проверяем результат
      expect(find.text('15.0'), findsOneWidget);
    });
  });
}
```

---

## 8. Локализация

### 8.1 Добавление строк

Необходимо добавить в `lib/l10n/app_*.arb`:

```json
{
  "constructionCategory": "Строительство",
  "constructionRectangleArea": "Площадь прямоугольника",
  "constructionTriangleArea": "Площадь треугольника",
  "constructionVolumeBox": "Объем параллелепипеда",
  "constructionSlopePercent": "Уклон в процентах",
  "constructionElevation": "Расчет превышений",
  // ... остальные строки
}
```

---

## 9. Временные оценки

| Этап | Время | Описание |
|------|------|----------|
| Этап 1 | 1-2 дня | Инфраструктура, сервисы, обновление роутера |
| Этап 2 | 2-3 дня | Расчеты приоритета 1 (5 расчетов) |
| Этап 3 | 2-3 дня | Расчеты приоритета 2 (5 расчетов) |
| Этап 4 | 2-3 дня | Расчеты приоритета 3 (3 расчета) |
| Этап 5 | 1-2 дня | Тестирование и доработка |
| **Итого** | **8-13 дней** | Полная реализация |

---

## 10. Приоритизация

### Рекомендуемый порядок реализации:

1. **Неделя 1:** Этап 1 + Этап 2 (инфраструктура + приоритет 1)
2. **Неделя 2:** Этап 3 (приоритет 2)
3. **Неделя 3:** Этап 4 + Этап 5 (приоритет 3 + тестирование)

---

## 11. Зависимости

### 11.1 Существующие сервисы
- `ISpecialFunctionsService` - для тригонометрии и геометрии
- `IUnitConversionService` - для конвертации единиц

### 11.2 Новые зависимости
- Нет (используем существующую инфраструктуру)

---

## 12. Риски и митигация

### 12.1 Риски
1. **Сложность конвертации единиц** - разные единицы для разных параметров
   - **Митигация:** Использовать существующий `UnitConversionService`

2. **Много экранов** - 13 новых экранов
   - **Митигация:** Использовать шаблоны и переиспользование компонентов

3. **Тестирование** - много сценариев
   - **Митигация:** Начать с юнит-тестов сервиса, затем виджет-тесты

---

## 13. Следующие шаги

1. ✅ Создать план (этот документ)
2. ⬜ Обсудить план с командой
3. ⬜ Начать реализацию Этапа 1
4. ⬜ Создать ConstructionService
5. ⬜ Реализовать первые 5 расчетов (приоритет 1)

---

**Версия документа:** 1.0  
**Последнее обновление:** 2024

