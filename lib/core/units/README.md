# Система единиц измерения

Единая библиотека для работы с единицами измерения и конвертации между ними.

## Структура

- `quantity.dart` - enum физических величин
- `unit.dart` - базовый класс единицы измерения
- `unit_value.dart` - значение с единицей измерения
- `temperature_unit.dart` - специальный класс для температуры
- `quantities/` - конкретные величины (length, pressure, temperature, и т.д.)

## Использование

### Базовый пример

```dart
import 'package:calc/core/units/units.dart';

// Создание значения
final length = UnitValue(2500, LengthUnits.millimeter);

// Конвертация в другую единицу
final meters = length.to(LengthUnits.meter);
print(meters.value); // 2.5

// Получение значения в базовой единице
final baseValue = length.inBase; // 2.5 (метры)
```

### Температура

```dart
final temp = UnitValue(100, TemperatureUnits.celsius);
final fahrenheit = temp.to(TemperatureUnits.fahrenheit);
print(fahrenheit.value); // 212.0
```

### Проверка величин

```dart
final length = UnitValue(10, LengthUnits.meter);
final weight = UnitValue(5, WeightUnits.kilogram);

// Это выбросит ArgumentError
try {
  length.to(WeightUnits.gram);
} catch (e) {
  print('Ошибка: нельзя конвертировать длину в вес');
}
```

## Принципы

1. **Quantity** - ключевая ось системы. Нет конвертации между разными Quantity.
2. Каждая величина имеет базовую единицу (например, метр для длины, Паскаль для давления).
3. Температура - особый случай с кастомными функциями конвертации.
4. Все конвертации выполняются через базовую единицу (кроме температуры).

## Доступные величины

- `LengthUnits` - длина
- `PressureUnits` - давление
- `TemperatureUnits` - температура
- `WeightUnits` - масса/вес
- `PowerUnits` - механическая мощность
- `DensityUnits` - плотность
- `TorqueUnits` - крутящий момент
- `MomentUnits` - момент
- `FlowRateUnits` - скорость потока
- `WeightOfLiquidsUnits` - вес жидкостей
- `ElectricalCurrentUnits` - электрический ток
- `ElectricalVoltageUnits` - электрическое напряжение
- `ElectricalPowerUnits` - электрическая мощность

