# Golden Tests для калькулятора

## Обзор

Golden-тесты фиксируют визуальное отображение дисплея калькулятора, гарантируя, что форматирование не «поползёт» при рефакторингах.

## Структура

```
test/golden/
├── display/
│   ├── calculator_display_golden_test.dart  # Основные golden-тесты дисплея
│   └── README.md                             # Документация по golden-тестам дисплея
└── README.md
```

## Запуск тестов

### Первый запуск (генерация golden-файлов)

```bash
flutter test --update-goldens test/golden/
```

### Обычный запуск

```bash
flutter test test/golden/
```

### Запуск конкретного теста

```bash
flutter test test/golden/display/calculator_display_golden_test.dart
```

## Обновление golden-файлов

⚠️ **ВНИМАНИЕ**: Обновляй golden-файлы **только осознанно**, когда:

- Изменился формат отображения по требованию
- Исправлен баг форматирования
- Добавлена новая функция отображения

**НЕ обновляй** golden-файлы автоматически при каждом запуске.

### Как обновить

1. Убедись, что новое отображение **правильное**
2. Запусти: `flutter test --update-goldens test/golden/`
3. Проверь diff в git
4. Закоммить изменения

## Что тестируется

### ✅ Тестируется

- Формат чисел (дроби, десятичные)
- Арифметические результаты (деление не превращается в дробь)
- Дроби (отображаются только в режиме дроби)
- Pipe-функции (`TRAV`, `TO`, `CUT`, `IARC`, `CARC`, `OARC`)
- Ошибки (`ERROR`)

### ❌ НЕ тестируется

- Весь экран калькулятора
- Кнопки
- Layout
- Анимации

## Структура теста

```dart
testWidgets('Display shows fraction 3/8', (WidgetTester tester) async {
  await GoldenDisplayHelper.pumpDisplay(tester, '3/8');

  await expectLater(
    find.byKey(const Key('calculator-display-text')),
    matchesGoldenFile('golden/display/measurement/fraction_3_8.png'),
  );
});
```

## Troubleshooting

### Тесты падают из-за шрифтов

**Решение**: Используй встроенный `monospace` или подключи font в `pubspec.yaml`

### Тесты падают на CI

**Решение**: Убедись, что в `pubspec.yaml` есть:

```yaml
flutter:
  uses-material-design: true
```

### Golden-файлы не генерируются

**Решение**: Проверь, что путь к golden-файлу **относительный** к `test/`:

```dart
matchesGoldenFile('golden/display/measurement/fraction_3_8.png')
```

## Добавление нового теста

1. Добавь тест в `calculator_display_golden_test.dart`
2. Запусти с `--update-goldens` для генерации изображения
3. Проверь, что изображение корректное
4. Закоммить тест и golden-файл

## Best Practices

1. **Один тест = один golden-файл**
2. **Именуй файлы понятно**: `fraction_3_8.png`, не `test1.png`
3. **Группируй по категориям**: все measurement в одной папке
4. **Не тестируй edge cases через golden**: используй unit-тесты
5. **Обновляй golden только при необходимости**: не автоматически
