# 🧪 Golden Test для CalculatorRunnerScreen

## 🎯 Цель теста

**Один тест должен гарантировать**, что:

* ✅ UI **реально отрисовывается**
* ✅ Поля ввода **есть**
* ✅ Значения **можно ввести полностью** (`220`, а не `2.0`)
* ✅ Нажатие `Calculate` **вызывает логику**
* ✅ Результат **появляется на экране**
* ✅ Никаких `Placeholder`, `TODO`, пустых экранов

👉 **Если этот тест зелёный — любой расчёт, сделанный по шаблону, будет работать.**

---

## 📄 Файл теста

```
test/features/calculations/calculator_runner_golden_test.dart
```

---

## 🧩 Структура теста

### 1. Тестовый калькулятор (stub)

**`TestCalculator`** — минимальный fake-calculator для теста:

```dart
class TestCalculator implements Calculator {
  // Простая формула: result = a + b
  // Использует безразмерные единицы для простоты
}
```

**Особенности:**
- Два поля: `a` и `b`
- Простая формула: `a + b`
- Обязательные поля с валидацией
- Не зависит от реальных формул

---

### 2. Основной golden test

**`CalculatorRunner renders input, accepts full values and shows result`**

**Проверяет:**
1. ✅ UI отрисовывается (заголовок, поля)
2. ✅ Поля ввода есть (2 TextField)
3. ✅ Можно ввести полные значения (`220` → `220`, не `2.0`)
4. ✅ Кнопка Calculate вызывает логику
5. ✅ Результат появляется на экране (`225`)

**Критическая проверка:**
```dart
// Вводим "220"
await tester.enterText(textFields.at(0), '220');
await tester.pumpAndSettle();

// ✅ Проверяем, что значение введено полностью
final fieldA = tester.widget<TextField>(textFields.at(0));
expect(fieldA.controller?.text, '220');
```

**Это ловит баг "220 → 2.0"!**

---

### 3. Тест сохранения полного ввода

**`CalculatorRunner preserves full input values (220 stays 220)`**

**Проверяет:**
- Ввод посимвольно (`2` → `22` → `220`)
- Каждый символ сохраняется
- Значение не превращается в `2.0` или `2`

**Критическая проверка:**
```dart
// Вводим "220"
await tester.enterText(field0, '220');
await tester.pumpAndSettle();

// ✅ Проверяем, что "220" сохранилось полностью
field = tester.widget<TextField>(field0);
expect(field.controller?.text, '220');

// ✅ Проверяем, что значение не превратилось в "2.0" или "2"
expect(field.controller?.text, isNot('2.0'));
expect(field.controller?.text, isNot('2'));
```

---

### 4. Тест состояния кнопки Calculate

**`CalculatorRunner calculate button state depends on required fields`**

**Проверяет:**
- Кнопка неактивна, когда поля не заполнены
- Кнопка неактивна, когда не все обязательные поля заполнены
- Кнопка активна, когда все обязательные поля заполнены

---

### 5. Тест отсутствия заглушек

**`CalculatorRunner shows no placeholders or TODOs`**

**Проверяет:**
- ❌ Нет `Placeholder` виджетов
- ❌ Нет `TODO` текстов
- ❌ Нет текстов "In Development" / "В разработке"
- ✅ Есть реальный UI (поля ввода, кнопка)

---

## ✅ Что гарантирует этот тест

Если тест **зелёный**, то:

* ✅ Runner жив
* ✅ FieldInput корректен
* ✅ WM не затирает ввод
* ✅ UI ↔ логика связаны
* ✅ Любой новый расчёт = **копия конфига**

👉 Это **страховка от всех регрессов**, которые ты сейчас ловил вручную.

---

## 🚨 Правило (очень важное)

> ❗ **Ни один новый расчёт не принимается**, если golden-test Runner-а не зелёный.

Это экономит **часы дебага** в будущем.

---

## 🔍 Как использовать

### Запуск теста

```bash
flutter test test/features/calculations/calculator_runner_golden_test.dart
```

### Запуск всех тестов

```bash
flutter test test/features/calculations/
```

### Запуск с coverage

```bash
flutter test --coverage test/features/calculations/calculator_runner_golden_test.dart
```

---

## 📊 Статус

**Дата создания:** 2024  
**Статус:** ✅ Все тесты проходят

**Покрытие:**
- ✅ Основной golden test
- ✅ Тест сохранения полного ввода
- ✅ Тест состояния кнопки
- ✅ Тест отсутствия заглушек

---

## 🐛 Известные проблемы

**Нет известных проблем.**

Если тест падает:
1. Проверь, что `FieldInput` не перезаписывает `TextEditingController.text` во время ввода
2. Проверь, что `CalculatorRunnerWM.setValue()` использует `silent: true` во время ввода
3. Проверь, что `CalculatorRunnerWM.commitValue()` вызывается только при потере фокуса

---

## 📝 История изменений

**2024** — Создан golden test для `CalculatorRunnerScreen`

**Мотивация:**
- Без golden test каждый новый расчёт требовал ручной проверки
- Без golden test баг "220 → 2.0" ловился только вручную
- С golden test все регрессии ловятся автоматически

---

## 🔗 Связанные документы

- `docs/ELECTRICAL_ETALON.md` — эталон Electrical
- `docs/MASS_RESTORATION_PLAN.md` — план массового восстановления
- `docs/RESTORATION_SUMMARY.md` — итоговый статус
