# 🔁 ConverterRunnerScreen — эталон

**Дата создания:** 2024  
**Статус:** ✅ Полностью реализован и протестирован

---

## 🎯 Цель

Отдельный Runner для конвертеров единиц измерения, который:

* ✅ Не ломает калькулятор
* ✅ Не использует expression
* ✅ Корректно работает с **offset units** (°C ↔ °F ↔ K)
* ✅ Масштабируется на десятки конвертеров
* ✅ Фикс ввода: "220" вводится полностью, не превращается в "2.0"

---

## 📁 Архитектура

```
ConverterRunnerScreen
 ├─ ConverterWM
 │   ├─ value
 │   ├─ fromUnit
 │   ├─ toUnit
 │   └─ convert()
 ├─ ValueInput (editable)
 ├─ UnitRow (from/to + swap)
 └─ ResultField (readonly)
```

**Ключевые принципы:**
- ❌ Никаких операторов
- ❌ Никаких memory
- ❌ Никаких кнопок калькулятора
- ✅ Только одно число
- ✅ Только конвертация

---

## 📄 Структура файлов

### Domain

- `lib/features/calculations/domain/converters/converter_config.dart` — конфигурация конвертера
- `lib/features/calculations/domain/converters/converters_registry.dart` — реестр конвертеров

### Presentation

- `lib/features/calculations/presentation/screens/converter_runner/converter_runner_screen.dart` — главный экран
- `lib/features/calculations/presentation/screens/converter_runner/converter_wm.dart` — логика конвертации
- `lib/features/calculations/presentation/screens/converter_runner/widgets/converter_body.dart` — тело экрана
- `lib/features/calculations/presentation/screens/converter_runner/widgets/value_input.dart` — поле ввода
- `lib/features/calculations/presentation/screens/converter_runner/widgets/unit_row.dart` — строка с единицами
- `lib/features/calculations/presentation/screens/converter_runner/widgets/result_field.dart` — поле результата

### Tests

- `test/features/calculations/converter_runner_golden_test.dart` — golden test

---

## 🔧 Компоненты

### 1. ConverterConfig

**Декларативная конфигурация конвертера:**

```dart
class ConverterConfig {
  final String id;
  final String titleKey;
  final Quantity quantity;
  final Unit defaultFrom;
  final Unit defaultTo;
}
```

**Примеры:**
- Объём: `liter` → `gallon`
- Температура: `celsius` → `fahrenheit`
- Давление: `bar` → `psi`

---

### 2. ConverterWM

**Логика конвертации:**

```dart
class ConverterWM extends ChangeNotifier {
  double _value = 0.0;
  Unit _from;
  Unit _to;
  double _result = 0.0;

  void setValue(double v) { ... }
  void setFrom(Unit unit) { ... }
  void setTo(Unit unit) { ... }
  void swapUnits() { ... }
  void _recalculate() { ... }
}
```

**Ключевые особенности:**
- Использует `UnitValue.to()` для корректной обработки offset units
- Автоматически пересчитывает результат при изменении любого параметра
- Чистая логика, легко тестируется

---

### 3. ValueInput

**Поле ввода с фиксом "220 → 220":**

```dart
class ValueInput extends StatefulWidget {
  final double value;
  final Unit unit;
  final ValueChanged<double> onChanged;
}
```

**Критические особенности:**
- Использует `_isEditing` флаг для предотвращения перезаписи во время ввода
- Синхронизация контроллера ТОЛЬКО при внешних изменениях
- НЕ форматирует обратно в строку во время ввода

---

### 4. UnitRow

**Строка с единицами и кнопкой swap:**

```dart
class UnitRow extends StatelessWidget {
  final Unit from;
  final Unit to;
  final List<Unit> availableUnits;
  final ValueChanged<Unit> onFromChanged;
  final ValueChanged<Unit> onToChanged;
  final VoidCallback onSwap;
}
```

**Особенности:**
- Два `DropdownButton<Unit>` для выбора единиц
- Кнопка swap (`Icons.swap_horiz`) для обмена единицами местами
- Автоматически получает доступные единицы из `UnitsRegistry`

---

### 5. ResultField

**Поле результата (readonly):**

```dart
class ResultField extends StatelessWidget {
  final double value;
  final Unit unit;
}
```

**Особенности:**
- Отображает результат в крупном шрифте
- Форматирует число (убирает лишние нули)
- Readonly (не редактируется)

---

## 🧪 Golden Test

**Файл:** `test/features/calculations/converter_runner_golden_test.dart`

**Покрытие:**
- ✅ Конвертация объёма (литры → галлоны)
- ✅ Конвертация температуры (°C → °F)
- ✅ Сохранение полного ввода ("220" → "220")
- ✅ Функция swap единиц

**Статус:** ✅ Все тесты проходят

---

## 📊 Реализованные конвертеры

| Конвертер | ID | Quantity | Default From | Default To |
|-----------|----|----------|--------------|------------|
| Объём | `volume` | Volume | Liter | Gallon |
| Температура | `temperature` | Temperature | Celsius | Fahrenheit |
| Давление | `pressure` | Pressure | Bar | PSI |

---

## 🚀 Добавление нового конвертера

### Шаг 1: Добавить в ConvertersRegistry

```dart
// lib/features/calculations/domain/converters/converters_registry.dart
static final List<ConverterConfig> all = [
  // ... существующие ...
  
  ConverterConfig(
    id: 'length',
    titleKey: 'Конвертер длины',
    quantity: Quantity.length,
    defaultFrom: LengthUnits.meter,
    defaultTo: LengthUnits.foot,
  ),
];
```

### Шаг 2: Готово!

**Больше ничего делать не нужно!**

- ✅ UI работает автоматически
- ✅ Конвертация работает автоматически
- ✅ Swap работает автоматически

---

## ✅ Критерии "Конвертер готов"

- [ ] Добавлен в `ConvertersRegistry.all`
- [ ] Использует существующую `Quantity`
- [ ] Golden test проходит
- [ ] Ручной тест: ввод → конвертация → результат

---

## 🔒 Правила (не нарушать)

### ❌ Запрещено:

- Использовать `CalculatorRunner` для конвертеров
- Добавлять операторы в конвертер
- Добавлять memory в конвертер
- Использовать выражения в конвертере
- Перезаписывать `TextEditingController.text` во время ввода

### ✅ Разрешено:

- Использовать `UnitValue.to()` для конвертации
- Использовать `UnitsRegistry.forQuantity()` для получения единиц
- Использовать `TemperatureUnit` для температуры
- Использовать `_isEditing` флаг для фикса ввода

---

## 📝 История изменений

**2024** — Создан `ConverterRunnerScreen` как отдельный Runner для конвертеров

**Мотивация:**
- Конвертеры — это не расчёты, а single-value transform
- Нужен отдельный режим без операторов и выражений
- Корректная работа с offset units (температура)
- Фикс ввода: "220" → "220", не "2.0"

---

## 🔗 Связанные документы

- `docs/ELECTRICAL_ETALON.md` — эталон Electrical
- `docs/GOLDEN_TEST_RUNNER.md` — golden test для CalculatorRunner
- `docs/MASS_RESTORATION_PLAN.md` — план массового восстановления
