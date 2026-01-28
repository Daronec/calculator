# Архитектура системы калькуляторов

## 🚨 СТРОГИЕ ПРАВИЛА (не нарушать)

### 1. Формулы живут ТОЛЬКО в `core/calculators`
- ❌ Запрещено: формулы в UI, WM, Model
- ✅ Разрешено: только в классах, реализующих `Calculator`

### 2. Конвертация ТОЛЬКО через `core/units`
- ❌ Запрещено: `switch` по единицам в UI
- ❌ Запрещено: helper'ы для конвертации
- ✅ Разрешено: только `UnitValue.to(Unit)`

### 3. UI не содержит бизнес-логики
- ❌ Запрещено: `TextEditingController` в калькуляторах
- ❌ Запрещено: `double` без `UnitValue`
- ❌ Запрещено: формулы в экранах
- ✅ Разрешено: только `CalculatorRunnerScreen`

### 4. Один маршрут для всех калькуляторов
- ❌ Запрещено: отдельные routes для каждого калькулятора
- ❌ Запрещено: `Navigator.push` для калькуляторов
- ✅ Разрешено: только `CalculatorRunnerRoute`

### 5. Новые screen/wm под калькуляторы запрещены
- ❌ Запрещено: создавать `*_screen.dart` для калькуляторов
- ❌ Запрещено: создавать `*_wm.dart` для калькуляторов
- ✅ Разрешено: только `Calculator` в `core/calculators`

## 📁 Структура

```
core/
 ├─ calculators/          # Все калькуляторы
 │  ├─ calculator.dart     # Контракт
 │  ├─ schema.dart         # Схема полей
 │  ├─ field.dart          # Поле ввода
 │  ├─ validators.dart     # Валидация
 │  └─ calculator_registry.dart  # Реестр
 │
 └─ units/                 # Единицы измерения
    ├─ unit_value.dart     # Значение + единица
    ├─ units_registry.dart # Реестр единиц
    └─ quantities/         # Конкретные величины

features/calculations/presentation/
 └─ screens/
    ├─ calculator_runner/  # Единственный экран
    └─ calculators_categories/  # Список калькуляторов
```

## 🔄 Процесс добавления калькулятора

1. Создать класс в `core/calculators/`:
   ```dart
   class MyCalculator implements Calculator {
     @override
     CalculatorSchema get schema => ...;
     
     @override
     List<CalculationResult> calculate(...) => ...;
   }
   ```

2. Зарегистрировать в `CalculatorRegistry`:
   ```dart
   CalculatorRegistry.all.add(
     CalculatorDescriptor(
       id: 'my_calc',
       title: 'My Calculator',
       category: CalculatorCategory.construction,
       calculator: MyCalculator(),
     ),
   );
   ```

3. Готово! UI подхватит автоматически.

## ⚠️ Частые ошибки (не делать так)

- ❌ Хранить `double` отдельно от единицы
- ❌ Конвертировать в UI
- ❌ Делать отдельные виджеты под каждую величину
- ❌ Хранить unit в `String`
- ❌ Писать формулы в WM
- ❌ Использовать `switch` по типам калькуляторов

## 🧪 Тестирование

Тесты пишутся **только** для `core/calculators` и `core/units`.
UI не тестируется (это тупой рендер).

## 📚 Дополнительная документация

- [Units README](../units/README.md) - система единиц измерения
- [Calculator Examples](./examples/) - примеры калькуляторов

