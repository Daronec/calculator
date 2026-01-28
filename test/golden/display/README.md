# Golden-тесты для CalculatorDisplayService

## Назначение

Golden-тесты гарантируют визуальный контракт дисплея калькулятора и предотвращают регрессию бага "деление → дробь".

## Запуск

### Первый запуск (генерация golden-файлов)

```bash
flutter test --update-goldens test/golden/display/calculator_display_golden_test.dart
```

Это создаст PNG-файлы в `test/golden/display/`:
- `arithmetic_10.png` - арифметическое деление 20 ÷ 2 = 10
- `arithmetic_160.png` - арифметическое деление 20 ÷ 1 / 8 = 160
- `fraction_1_8.png` - дробь 1/8
- и другие...

### Обычный запуск

```bash
flutter test test/golden/display/calculator_display_golden_test.dart
```

Тесты сравнят текущий вывод с сохранёнными golden-файлами.

## Критические golden-тесты

### Регрессионный тест: дробь → деление

Самый важный тест - `РЕГРЕССИЯ: Дробь затем деление не "залипает" дробный режим`.

Он гарантирует, что:
1. После ввода дроби `1/8`
2. И затем деления `20 ÷ 2`
3. Результат отображается как `10` (арифметика)
4. НЕ как `10/1` или любая другая дробь

## Обновление golden-файлов

⚠️ **Внимание**: Обновляйте golden-файлы только если изменение форматирования намеренное!

Если вы изменили форматирование и это ожидаемое изменение:

```bash
flutter test --update-goldens test/golden/display/calculator_display_golden_test.dart
```

## Структура файлов

```
test/golden/display/
  calculator_display_golden_test.dart  # Тесты
  golden_display_helper.dart           # Хелперы для тестов
  arithmetic_10.png                     # Golden-файлы
  arithmetic_160.png
  fraction_1_8.png
  ...
```
