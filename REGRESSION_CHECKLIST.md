# 🧪 Финальный регрессионный чеклист

> **Рекомендация**: Прогонять чеклист **перед каждым релизом** и **после крупных рефакторингов**.

---

## 0. Базовая стабильность (Smoke)

- [ ] Приложение запускается без ошибок
- [ ] Экран калькулятора открывается
- [ ] Нажатие любой кнопки **не приводит к крэшу**
- [ ] Дисплей всегда показывает значение (не пусто)

---

## 1. Ввод измерений (MeasurementInput FSM)

### 1.1 Целые, десятичные, дроби

- [ ] `7` → `7`
- [ ] `2 • 5` → `2.5`
- [ ] `1 / 8` → `1/8`
- [ ] `3 /` → `3/16` (по текущей resolution)
- [ ] Десятичные и дроби **не смешиваются** (`2.5 /` — игнор `/`)

### 1.2 Автодополнение

- [ ] `0 /` → `0`
- [ ] `unit` завершает ввод измерения
- [ ] `=` завершает MeasurementInput

---

## 2. Форматирование фут–дюйм

- [ ] `5 ft 3 / 2 in` → `5′-3 1/2″`
- [ ] `12 ft` → `12′-0″`
- [ ] `11.9375 in` → `0′-11 15/16″`
- [ ] Отсутствие «-0/16» или мусорных дробей

---

## 3. Angle / Slope FSM

- [ ] Ввод угла → отображается в **DEG**
- [ ] `Conv + Angle` → `%`
- [ ] `Conv + Angle` → `in/ft`
- [ ] `Conv + Angle` → обратно `DEG`
- [ ] Угол из Pipe-расчёта корректно подхватывается
- [ ] Ввод нового угла заменяет calculated → manual

---

## 4. Pipe: Run / Offset / Travel

### 4.1 Расчёты

- [ ] `RUN + OFST` → считает `TRAV`
- [ ] `RUN + TRAV` → считает `OFST`
- [ ] `OFST + TRAV` → считает `RUN`
- [ ] Угол пересчитывается корректно

### 4.2 Travel Cycle

- [ ] `TRAV` → показывает Travel
- [ ] `Conv + TRAV` → `FIT°`
- [ ] `Conv + TRAV` → `IARC`
- [ ] `Conv + TRAV` → `CARC`
- [ ] `Conv + TRAV` → `OARC`
- [ ] `Conv + TRAV` → возвращается `TRAV`

---

## 5. Pipe Size / Elbow Type → TO

- [ ] Выбор Pipe Size **обязателен**
- [ ] LR / SR корректно меняют TO
- [ ] Изменение Angle → TO пересчитывается
- [ ] TO = Center Arc (не путается с CUT)

---

## 6. T.O. / ARC Cycle

- [ ] `TO` → показывает Take-Out
- [ ] `Conv + TO` → `IARC`
- [ ] `Conv + TO` → `CARC`
- [ ] `Conv + TO` → `OARC`
- [ ] `Conv + TO` → обратно `TO`
- [ ] Значения соответствуют выбранному Pipe + Elbow

---

## 7. CUT (Cutback)

- [ ] Формула: `CUT = TRAV − TO − GAP`
- [ ] `GAP` по умолчанию = 0
- [ ] CUT **не зависит от Conv**
- [ ] Отрицательный CUT → `0`
- [ ] Изменение GAP / TO / TRAV → CUT меняется

---

## 8. Flow / Velocity / Pressure

### 8.1 Flow Cycle

- [ ] `Flow` → `GPM`
- [ ] `Conv + Flow` → `CFM`
- [ ] `Conv + Flow` → `CFS`
- [ ] `Conv + Flow` → `L/S`
- [ ] `Conv + Flow` → `m³/s`
- [ ] Цикл возвращается к `GPM`

### 8.2 Velocity Cycle

- [ ] `Velocity` → `FPS`
- [ ] `Conv + Velocity` → `FPM`
- [ ] `Conv + Velocity` → `m/s`
- [ ] Возврат к `FPS`

### 8.3 Pressure Cycle

- [ ] `Pressure` → `PSI`
- [ ] `Conv + Pressure` → `PSF`
- [ ] `Conv + Pressure` → `inHg`
- [ ] `Conv + Pressure` → `BAR`
- [ ] `Conv + Pressure` → `kPa`
- [ ] Возврат к `PSI`

---

## 9. Conv Mode (split)

- [ ] Conv цикличен: `none → unitConversion → resultCycle → none`
- [ ] В `unitConversion`:
  - [ ] цифры вводят sourceValue
  - [ ] unit выбираются корректно
- [ ] В `resultCycle`:
  - [ ] кнопки циклят результаты
- [ ] Conv сбрасывается при Clear All

---

## 10. Memory

- [ ] `Store` сохраняет значение
- [ ] `Rcl` возвращает сохранённое
- [ ] `M+` добавляет
- [ ] `M-` вычитает
- [ ] `MC` очищает
- [ ] Memory **не ломает Pipe / Conv**

---

## 11. Clear / Clear All

### 11.1 Clear (C)

- [ ] Очищает текущий ввод
- [ ] **НЕ** сбрасывает PipeContext
- [ ] **НЕ** сбрасывает Cycles
- [ ] **НЕ** сбрасывает Conv

### 11.2 Clear All (AC)

- [ ] Сбрасывает MeasurementInput
- [ ] Сбрасывает Expression
- [ ] Сбрасывает PipeContext
- [ ] Сбрасывает все Cycles
- [ ] Conv → `none`
- [ ] Prefs сохраняются

---

## 12. Display (Golden)

- [ ] Все golden-тесты проходят
- [ ] Формат дробей не «пополз»
- [ ] Формат фут–дюйм стабильный
- [ ] Нет обрезанных символов (`′`, `″`, `°`)

---

## 13. Архитектура (быстрая проверка)

- [ ] В controller'ах нет `dart:math`
- [ ] В domain нет UI / ValueNotifier
- [ ] CalculatorPipeFunctionsHandler — тонкий
- [ ] CalcButtonController — оркестратор
- [ ] Каждый controller покрыт unit-тестами

---

## 14. Финальный smoke-сценарий (обязательный)

```
Pipe Size: 2"
Elbow: LR
OFST 10"
RUN 12"
TRAV → OK
Conv + TRAV → FIT°
TO → OK
GAP 1/8"
CUT → OK
Clear
Conv + TRAV → всё ещё OK
Clear All
TRAV → NO DATA
```

✔ Если проходит — **релиз готов**

---

## 📝 Примечания

### Как использовать чеклист

1. **Перед релизом**: Прогони все пункты вручную
2. **После рефакторинга**: Проверь затронутые секции
3. **При баг-репорте**: Отметь, какой пункт не проходит

### Автоматизация

- Пункты 0, 1, 4, 7, 8, 9, 10, 11 — можно автоматизировать через unit-тесты
- Пункт 12 — автоматизирован через golden-тесты
- Пункт 14 — рекомендуется ручная проверка

---

## 🔗 Связанные файлы

- `test/golden/display/` — golden-тесты дисплея
- `test/features/calculator/engine/` — unit-тесты engine
- `test/features/calculator/domain/` — unit-тесты domain
