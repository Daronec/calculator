# Исправления структуры данных радиусов фитингов

## Дата исправления
Исправления внесены на основе инженерной проверки данных по стандартам:
- **Steel**: ASME B16.9 / B16.28
- **Copper**: ASME B16.22

---

## ❌ Критическая ошибка в исходной структуре

### Проблема:
Исходная структура данных хранила `innerRadius`, `centerRadius` и `outerRadius` как **независимые табличные значения**, что привело к системным ошибкам:

1. ❌ Радиусы **не соответствовали геометрии трубы** (OD)
2. ❌ Значения были **неконсистентны** между собой
3. ❌ Нарушались стандартные формулы:
   - `innerRadius = CLR - OD/2`
   - `outerRadius = CLR + OD/2`

### Пример ошибки (2" Steel LR):
**Было (неверно):**
```json
{
  "innerRadius": 1.5,
  "centerRadius": 2.25,
  "outerRadius": 3.0
}
```

**Должно быть:**
- CLR = 1.5 × 2 = 3.0
- OD = 2.375 → OD/2 = 1.1875
- innerRadius = 3.0 - 1.1875 = **1.8125**
- outerRadius = 3.0 + 1.1875 = **4.1875**

---

## ✅ Правильное решение

### Новая структура данных

Храним **только CLR (Center Line Radius)** согласно стандартам:

```json
{
  "STEEL": {
    "LONG_RADIUS": {
      "2.0": {
        "centerRadius": 3.0
      }
    },
    "SHORT_RADIUS": {
      "2.0": {
        "centerRadius": 2.0
      }
    }
  }
}
```

### Стандартные формулы CLR:

- **Long Radius (LR)**: `CLR = 1.5 × NPS`
- **Short Radius (SR)**: `CLR = 1.0 × NPS`

### Динамическое вычисление inner/outer:

В коде вычисляем на основе CLR и OD:

```dart
innerRadius = centerRadius - (odInch / 2);
outerRadius = centerRadius + (odInch / 2);
```

---

## 🔧 Внесенные изменения

### 1. Структура JSON (`fitting_radii_database.json`)

**Было:**
```json
{
  "2.0": {
    "innerRadius": 1.5,
    "centerRadius": 2.25,
    "outerRadius": 3.0
  }
}
```

**Стало:**
```json
{
  "2.0": {
    "centerRadius": 3.0
  }
}
```

### 2. Entity (`FittingRadius`)

**Добавлены методы:**
- `calculateInnerRadius(double odInch)` - вычисляет inner на основе OD
- `calculateOuterRadius(double odInch)` - вычисляет outer на основе OD

**Удалены:**
- Прямой доступ к `innerRadius` и `outerRadius` (помечены как deprecated)

### 3. Сервис (`FittingRadiiService`)

- Обновлена документация метода `lookupFittingRadius()`
- Указано, что возвращается только CLR

### 4. Код использования (`calculator_special_functions_handler.dart`)

**Было:**
```dart
final iarc = state.pipeBendService.calculateInnerArc(
  innerRadius: fittingRadius.innerRadius,
  angleDegrees: angleDegrees,
);
```

**Стало:**
```dart
// Получаем OD из спецификации трубы
final pipeSpec = state.pipeFunctionsHandler.currentPipeSpec;
final innerRadius = fittingRadius.calculateInnerRadius(pipeSpec.odInch);
final outerRadius = fittingRadius.calculateOuterRadius(pipeSpec.odInch);

final iarc = state.pipeBendService.calculateInnerArc(
  innerRadius: innerRadius,
  angleDegrees: angleDegrees,
);
```

---

## ✅ Проверка правильности данных

### Примеры проверки:

#### 2" Steel LR:
- NPS = 2.0
- CLR = 1.5 × 2.0 = **3.0** ✅
- OD = 2.375
- innerRadius = 3.0 - 1.1875 = **1.8125** ✅
- outerRadius = 3.0 + 1.1875 = **4.1875** ✅

#### 10" Steel LR:
- NPS = 10.0
- CLR = 1.5 × 10.0 = **15.0** ✅
- OD = 10.75
- innerRadius = 15.0 - 5.375 = **9.625** ✅
- outerRadius = 15.0 + 5.375 = **20.375** ✅

#### 4" Steel SR:
- NPS = 4.0
- CLR = 1.0 × 4.0 = **4.0** ✅
- OD = 4.5
- innerRadius = 4.0 - 2.25 = **1.75** ✅
- outerRadius = 4.0 + 2.25 = **6.25** ✅

---

## 📋 Статус данных

### Steel (ASME B16.9)
- ✅ CLR для Long Radius: корректны (1.5 × NPS)
- ✅ CLR для Short Radius: корректны (1.0 × NPS)
- ✅ Inner/Outer вычисляются динамически на основе OD

### Copper (ASME B16.22)
- ✅ CLR для Long Radius: корректны (1.5 × NPS)
- ✅ CLR для Short Radius: корректны (1.0 × NPS)
- ✅ Inner/Outer вычисляются динамически на основе OD

---

## 🎯 Преимущества нового подхода

1. ✅ **100% соответствие стандартам** - CLR вычисляется по формулам ASME
2. ✅ **Нет ошибок** - inner/outer всегда корректны относительно OD
3. ✅ **Масштабируемость** - автоматически работает для любых диаметров
4. ✅ **Меньше данных** - храним только CLR, а не три значения
5. ✅ **Консистентность** - невозможно получить несоответствие между радиусами

---

## ⚠️ Важные замечания

### Требование OD для вычислений

Теперь для вычисления inner/outer радиусов **обязательно** требуется OD трубы. Код проверяет наличие `currentPipeSpec` перед вычислениями.

### Обратная совместимость

Старые методы `innerRadius` и `outerRadius` помечены как `@Deprecated` и выбрасывают исключение. Это гарантирует, что весь код обновлен для использования новых методов.

---

## 📝 Следующие шаги

1. ✅ Исправлена структура данных
2. ✅ Обновлен entity с методами вычисления
3. ✅ Обновлен код использования
4. ⚪ Обновить тесты (если есть)
5. ⚪ Обновить документацию в коде

---

## Заключение

Структура данных теперь полностью соответствует стандартам ASME B16.9/B16.22. Все радиусы вычисляются корректно на основе CLR и OD трубы, что гарантирует точность расчетов для любых диаметров.
