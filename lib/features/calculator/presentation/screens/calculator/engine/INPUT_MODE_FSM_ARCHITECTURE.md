# InputMode как FSM — Архитектурная модель

> **Этот документ определяет идеальную модель InputMode как конечного автомата (FSM),**
> которая архитектурно исключает баги вида «после `(` цифры не вводятся»
> и убирает скрытые состояния и флаги.

---

## 1️⃣ Почему текущая модель обречена

### ❌ Проблема текущей модели

Сейчас состояние ввода **распределено по флагам**, а не выражено явно:

* `InputMode.normal` (неопределённое состояние)
* Множество флагов:
  * `hasFeetInchInput`
  * `hasFractionInput`
  * `isSecondaryAllowed`
  * Implicit состояние «мы внутри выражения»

### 🔥 Классический баг

```
( → меняет expression
  → но НЕ меняет режим ввода
  → цифры идут в «неактивный numeric pipeline»
  → и silently игнорируются
```

> ❗ Это классический **«implicit state bug»**

---

## 2️⃣ Идеальная модель: InputMode как FSM

### 🎯 Главная идея

> **В каждый момент времени система находится ровно в одном режиме ввода.**
>
> В режиме ввода **ЗАРАНЕЕ ИЗВЕСТНО**, какие кнопки допустимы
> и **куда пойдёт цифра**.

### ✅ Целевая модель InputMode (МИНИМАЛЬНАЯ, но полная)

```dart
enum InputModeType {
  /// Ввод математического выражения:
  /// цифры, операторы, скобки
  expression,

  /// Ввод дроби 1/8, 3/16 и т.п.
  fraction,

  /// Ввод футы-дюймы (12' 3 1/4")
  feetInch,

  /// Ввод результата (после =)
  result,
}
```

❗ **Никаких**:

* `normal` (неопределённое состояние)
* `isSecondaryAllowed` (флаг вместо состояния)
* `hasSomethingInput` (скрытое состояние)

---

## 3️⃣ КЛЮЧЕВЫЕ ИНВАРИАНТЫ

### 🧠 Инвариант №1 (самый важный)

> **Цифра всегда добавляется в активный InputMode.**
>
> Не может быть «цифра нажата, но никуда не пошла».

Если цифра недопустима → **явная ошибка**, а не ignore.

**Реализация:**

```dart
void onDigit(String d) {
  switch (inputMode) {
    case InputModeType.expression:
      expression.append(d);
      break;
    case InputModeType.fraction:
      fraction.append(d);
      break;
    case InputModeType.feetInch:
      feetInch.append(d);
      break;
    case InputModeType.result:
      // Начинаем новое выражение
      expression.clear();
      expression.append(d);
      inputMode = InputModeType.expression;
      break;
  }
}
```

---

### 🧠 Инвариант №2

> **Оператор ВСЕГДА переводит в InputMode.expression**

Включая:

* `(`
* `)`
* `+ - × ÷ ^`

```dart
void onOperator(String op) {
  // 🔥 КРИТИЧЕСКИ ВАЖНО: После оператора ВСЕГДА переходим в режим expression
  inputMode = InputModeType.expression;
  
  // Сбрасываем временные режимы (fraction, feetInch)
  if (inputMode == InputModeType.fraction) {
    fraction.reset();
  }
  if (inputMode == InputModeType.feetInch) {
    feetInch.reset();
  }
  
  // Добавляем оператор в expression
  expression.append(op);
}
```

---

### 🧠 Инвариант №3

> **Скобка `(` — это не special case.**
> Это обычный оператор, который:

* добавляется в expression
* включает expression-mode

**Реализация:**

```dart
// Скобка обрабатывается как обычный оператор
onOperator('('); // → InputMode.expression
onOperator(')'); // → InputMode.expression
```

---

### 🧠 Инвариант №4

> Fraction / FeetInch — это ВРЕМЕННЫЕ режимы

Они:

* начинаются явно (через кнопку)
* **обязаны завершиться**
* **всегда возвращают значение в expression**

**Реализация:**

```dart
void startFraction() {
  inputMode = InputModeType.fraction;
  fractionBuffer.clear();
}

void confirmFraction() {
  final value = fractionBuffer.finalize();
  expression.setValue(value);
  inputMode = InputModeType.expression; // 🔒 всегда возвращаемся
}
```

---

## 4️⃣ FSM переходы (сердце модели)

### 🔁 Таблица переходов

| Текущее состояние | Событие          | Новое состояние    | Действие                          |
| ----------------- | ---------------- | ------------------ | --------------------------------- |
| expression        | digit            | expression         | `expression.append(digit)`        |
| expression        | operator         | expression         | `expression.append(operator)`     |
| expression        | `/` (empty expr)  | fraction           | `fraction.start()`                |
| expression        | feet/inch button | feetInch           | `feetInch.start()`                |
| expression        | `=`              | result             | `calculate()`                     |
| fraction          | digit            | fraction           | `fraction.append(digit)`          |
| fraction          | `/`               | fraction           | `fraction.onSlash()`              |
| fraction          | `=`               | expression         | `fraction.finalize()` → `expression.setValue()` |
| fraction          | operator         | expression         | `fraction.reset()`, `expression.append(operator)` |
| feetInch          | digit            | feetInch           | `feetInch.append(digit)`          |
| feetInch          | `'` или `"`       | feetInch           | `feetInch.onSeparator()`          |
| feetInch          | `=`               | expression         | `feetInch.finalize()` → `expression.setValue()` |
| feetInch          | operator         | expression         | `feetInch.reset()`, `expression.append(operator)` |
| result            | digit             | expression         | `expression.clear()`, `expression.append(digit)` |
| result            | operator          | expression         | `expression.clear()`, `expression.setValue(lastResult)`, `expression.append(operator)` |
| any               | Clear             | expression         | `expression.clear()`, `fraction.reset()`, `feetInch.reset()` |

---

## 5️⃣ Как выглядит код (ПРАВИЛЬНО)

### 🔹 Router (ключевая идея)

```dart
class InputModeRouter {
  final ValueNotifier<InputModeType> mode;
  final ExpressionInputController expression;
  final FractionInputController fraction;
  final FeetInchInputController feetInch;

  void onButtonPressed(CalcButton btn) {
    switch (mode.value) {
      case InputModeType.expression:
        handleExpressionInput(btn);
        break;

      case InputModeType.fraction:
        handleFractionInput(btn);
        break;

      case InputModeType.feetInch:
        handleFeetInchInput(btn);
        break;

      case InputModeType.result:
        handleResultInput(btn);
        break;
    }
  }

  void handleExpressionInput(CalcButton btn) {
    if (btn.isOperator) {
      expression.append(btn.text);
      mode.value = InputModeType.expression; // 🔒 всегда
      updateDisplay();
      return;
    }

    if (btn.isDigit) {
      expression.append(btn.text);
      updateDisplay();
      return;
    }

    if (btn.isFraction) {
      mode.value = InputModeType.fraction;
      fraction.start();
      return;
    }
  }
}
```

❗ **Никаких флагов. Никакой магии.**

---

### 🔹 Пример: `(`

```dart
void onOperator(String op) {
  // 🔥 КРИТИЧЕСКИ ВАЖНО: После оператора ВСЕГДА переходим в режим expression
  // Это гарантирует, что последующие цифры попадут в expression, а не в fraction
  
  // Сбрасываем временные режимы (fraction, feetInch)
  if (mode.value == InputModeType.fraction) {
    fraction.reset();
  }
  if (mode.value == InputModeType.feetInch) {
    feetInch.reset();
  }
  
  // Устанавливаем режим expression (после сброса временных режимов)
  mode.value = InputModeType.expression;
  
  // Добавляем оператор в expression
  await expression.onOperator(op);
}
```

---

### 🔹 Пример: вход во fraction

```dart
void startFraction() {
  mode.value = InputModeType.fraction;
  fractionBuffer.clear();
}
```

### 🔹 Выход из fraction

```dart
void confirmFraction() {
  final value = fractionBuffer.finalize();
  expression.setValue(value);
  mode.value = InputModeType.expression; // 🔒 всегда возвращаемся
}
```

---

## 6️⃣ Почему с этой моделью баг НЕВОЗМОЖЕН

### Сценарий: `( 2 + 3 ) × 4`

**Ход выполнения:**

1. `(` → `onOperator('(')` → `mode = expression` → `expression.append('(')`
2. `2` → `onDigit('2')` → `mode == expression` → `expression.append('2')`
3. `+` → `onOperator('+')` → `mode = expression` → `expression.append('+')`
4. `3` → `onDigit('3')` → `mode == expression` → `expression.append('3')`
5. `)` → `onOperator(')')` → `mode = expression` → `expression.append(')')`
6. `×` → `onOperator('×')` → `mode = expression` → `expression.append('×')`
7. `4` → `onDigit('4')` → `mode == expression` → `expression.append('4')`

👉 **Нет состояния**, в котором цифра:

* не разрешена
* не знает, куда идти

---

## 7️⃣ Какие баги эта модель закрывает НАВСЕГДА

✅ **Цифры после `(`** — всегда разрешены, т.к. `(` переводит в `expression`

✅ **Цифры после `+ - × ÷`** — всегда разрешены, т.к. оператор переводит в `expression`

✅ **Странные блокировки кнопок** — нет неопределённых состояний

✅ **Рассинхрон display / expression** — режим явный, состояние детерминированное

✅ **Hidden states** — все состояния явно определены в enum

✅ **«Иногда работает, иногда нет»** — поведение детерминированное по FSM

---

## 8️⃣ Минимальный набор тестов (обязателен)

```dart
// Инвариант №1: Цифра всегда добавляется
test('digits always append in expression mode', () {
  // ...
});

// Инвариант №2: Оператор всегда переводит в expression
test('operator always switches to expression mode', () {
  // ...
});

// Инвариант №3: Скобка — обычный оператор
test('parenthesis is treated as regular operator', () {
  // ...
});

// Инвариант №4: Временные режимы возвращаются в expression
test('fraction mode returns to expression', () {
  // ...
});

test('feet/inch mode returns to expression', () {
  // ...
});

// Критический тест: Цифры после скобки
test('digits allowed after opening parenthesis', () {
  // ...
});

// Критический тест: Ни одна цифра не игнорируется
test('no digit is ignored silently', () {
  // ...
});
```

---

## 9️⃣ Текущая реализация

### ✅ Что уже реализовано

1. **`InputModeRouter.onOperator()`** — гарантирует режим `expression` после оператора
2. **`ExpressionFSM`** — обрабатывает открывающую скобку `(` из пустого состояния
3. **Тесты** — покрывают критический сценарий `(2+3)×4`

### 🔄 Что нужно доработать

1. **Убрать `InputMode.normal`** — заменить на `InputModeType.expression` по умолчанию
2. **Убрать флаги** — `hasFeetInchInput`, `hasFractionInput` заменить на явные состояния
3. **Добавить `InputModeType.feetInch`** — если ещё не реализовано
4. **Добавить `InputModeType.result`** — для явного состояния после `=`

---

## 🔚 Короткий итог

> **InputMode — это FSM, а не enum для галочки.**
>
> Пока цифра может быть «нажата, но никуда не добавлена» —
> архитектура сломана.
>
> Предложенная модель **делает такие баги невозможными по определению**.

---

## 📚 Связанные документы

- `INPUT_MODE_ARCHITECTURE.md` — общая архитектура режимов ввода
- `expression_fsm.dart` — реализация FSM для выражения
- `input_mode_router.dart` — роутер режимов ввода

---

**Последнее обновление:** После исправления бага со скобками `(2+3)×4`
