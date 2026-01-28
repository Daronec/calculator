# Тесты для CalculatorDisplayService

## Обзор

Этот набор тестов гарантирует, что `CalculatorDisplayService` работает детерминированно и не путает деление с дробью.

## Структура тестов

### Unit-тесты
Unit-тесты для `CalculatorDisplayService` интегрированы в общие тесты калькулятора.

Быстрые unit-тесты, проверяющие логику форматирования без UI.

### Golden-тесты
📁 `test/golden/display/calculator_display_golden_test.dart`

Визуальные тесты, гарантирующие, что формат отображения не изменится.

## Критические сценарии

Эти тесты фиксируют основной баг "деление → дробь":

1. ✅ `20 ÷ 2 =` → `10` (арифметика, НЕ дробь)
2. ✅ `1 / 8 =` → `0.125` или `1/8` (дробь)
3. ✅ `20 ÷ 1 / 8 =` → `160` (арифметика, НЕ дробь)
4. ✅ Дробь → Деление не "залипает" дробный режим

## Запуск тестов

### Golden-тесты
```bash
# Первый запуск (генерация golden-файлов)
flutter test --update-goldens test/golden/display/calculator_display_golden_test.dart

# Обычный запуск
flutter test test/golden/display/calculator_display_golden_test.dart
```

### Все тесты
```bash
flutter test test/golden/display/
```

## Что проверяют тесты

### ✅ Арифметические результаты
- Деление отображается как десятичное число
- НЕ превращается в дробь
- НЕ "залипает" дробный режим

### ✅ Дроби
- Отображаются ТОЛЬКО в `DisplayResultKind.fraction`
- Форматируются корректно (1/8, 3/16 и т.д.)

### ✅ Смена контекста
- Переключение с дроби на арифметику сбрасывает дробный режим
- `setDisplayResultKind()` явно устанавливает контекст

### ✅ Регрессионные сценарии
- Все критические сценарии из пользовательского запроса
- Гарантия, что баг не вернётся

## Обновление golden-файлов

Если вы изменили форматирование и это ожидаемое изменение:

```bash
flutter test --update-goldens test/golden/display/calculator_display_golden_test.dart
```

⚠️ **Внимание**: Обновляйте golden-файлы только если изменение форматирования намеренное!

## Структура golden-файлов

Golden-файлы сохраняются в:
```
test/golden/display/
  - arithmetic_10.png
  - arithmetic_160.png
  - arithmetic_10_5.png
  - fraction_1_8.png
  - fraction_3_16.png
  - pipe_15_625_in.png
  - error.png
```

## Добавление новых тестов

При добавлении новых типов форматирования:

1. Добавьте golden-тест в `calculator_display_golden_test.dart`
2. Сгенерируйте golden-файлы: `flutter test --update-goldens`
