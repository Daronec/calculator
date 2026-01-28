
# Pipe Trades Pro — Подробное описание функций и реализации на Dart

_Этот документ расширяет руководство Pipe Trades Pro (Model 4095). Содержимое основывается на официальном руководстве пользователя._ fileciteturn0file0

> Важно: в ряде случаев калькулятор использует табличные данные (характеристики труб — OD, ID, толщина, радиусы фитингов и т.д.). В коде ниже я показываю, как организовать структуру данных и формулы. Точные табличные значения (приводимые в приложении A) следует загрузить в словарь/JSON и использовать в расчётах.

---

## Содержание
1. Основные кнопки и операции  
2. Ввод и парсинг линейных измерений (ft-in-frac)  
3. Память и Paperless Tape  
4. Конвертации (длина, объём, вес, температура)  
5. Тригонометрические функции и работа с треугольниками  
6. Функции труб: материал, тип, размер, данные о трубе  
7. Отводы: OFST, RUN, TRAV, FIT°, CUT, TO/IARC/CARC/OARC, GAP, BEND  
8. Поток/Скорость/Падение напора (гидравлика)  
9. Площадь, окружность, объём, вес с наполнением  
10. Примеры использования и тесты

---

## 1. Основные кнопки и операции
**Назначение:** базовые арифметические операции, порядок выполнения, скобки, степени, корни, обратное, смена знака, backspace.

**Как работает:** калькулятор использует порядок операций (PEMDAS-like) по умолчанию: скобки, функции одного аргумента, умножение/деление, сложение/вычитание. В пользовательских настройках можно переключить на последовательный (chain) метод.  

**Как реализовать в коде (Dart):** использовать парсер выражений (shunting-yard) или библиотеку. Ниже — простая реализация обратной польской записи (RPN) для выражений и функций.

```dart
// Простая RPN-поддержка — пример (не полный парсер)
double evaluateRPN(List<String> tokens) {
  final stack = <double>[];
  for (final t in tokens) {
    if (double.tryParse(t) != null) {
      stack.add(double.parse(t));
    } else if (t == '+') {
      final b = stack.removeLast(), a = stack.removeLast();
      stack.add(a + b);
    } else if (t == '-') {
      final b = stack.removeLast(), a = stack.removeLast();
      stack.add(a - b);
    } else if (t == '*') {
      final b = stack.removeLast(), a = stack.removeLast();
      stack.add(a * b);
    } else if (t == '/') {
      final b = stack.removeLast(), a = stack.removeLast();
      stack.add(a / b);
    } else if (t == 'sin') {
      final a = stack.removeLast();
      stack.add(sin(a));
    } // добавить остальные функции...
  }
  return stack.last;
}
```

---

## 2. Ввод и парсинг линейных измерений (ft-in-frac)
**Назначение:** ввод значений в формате `фут-дюйм-дробь` (например, `5' 3 1/2"`) и их конвертация в десятичные футы/дюймы/метры.

**Как работает:** парсер отделяет футы, дюймы и дробную часть (числитель/знаменатель). Если знаменатель не введён, используется настройка дробного разрешения (1/16 по умолчанию).

**Dart: пример функции парсинга и форматирования.**

```dart
class ImperialLength {
  final int feet;
  final int inches;
  final int num; // numerator
  final int den; // denominator

  ImperialLength({this.feet=0, this.inches=0, this.num=0, this.den=1});

  double toInches() {
    return feet * 12 + inches + (den != 0 ? num / den : 0.0);
  }

  double toFeetDecimal() => toInches() / 12.0;

  double toMeters() => toInches() * 0.0254;

  @override
  String toString() {
    if (num == 0) return "${feet}' ${inches}\"";
    return "${feet}' ${inches} ${num}/${den}\"";
  }

  // Парсер простого ввода, пример: "5' 3 1/2\""
  static ImperialLength parse(String s) {
    final ftRegex = RegExp(r"(\d+)\s*'");
    final inRegex = RegExp(r"(\d+)\s*(?:\"|in)");
    final fracRegex = RegExp(r"(\d+)\s*/\s*(\d+)");
    int ft=0, inch=0, n=0, d=1;
    final ftMatch = ftRegex.firstMatch(s);
    if (ftMatch != null) ft = int.parse(ftMatch.group(1)!);
    final inMatch = inRegex.firstMatch(s);
    if (inMatch != null) inch = int.parse(inMatch.group(1)!);
    final fMatch = fracRegex.firstMatch(s);
    if (fMatch != null) { n = int.parse(fMatch.group(1)!); d = int.parse(fMatch.group(2)!); }
    return ImperialLength(feet: ft, inches: inch, num: n, den: d);
  }
}
```

---

## 3. Память и Paperless Tape
**Назначение:** хранить промежуточные значения; Paperless Tape отображает историю последних N (30) операций.

**Как работает:** память может быть накопительной (M+) или регистровой (M1–M9). Paperless Tape — очередь фиксированного размера, куда записываются операции как тексты (или структуры с типом/значением).

**Dart: структура памяти и tape.**

```dart
class MemoryRegisters {
  double accumulator = 0.0; // для M+
  final Map<int, double> regs = { for (var i=1;i<=9;i++) i:0.0};

  void addToAccumulator(double v){ accumulator += v; }
  void storeReg(int idx, double v){ regs[idx]=v; }
  double recallReg(int idx) => regs[idx]!;
  void clearAll() { accumulator = 0.0; regs.updateAll((k,v)=>0.0); }
}

class PaperlessTape {
  final int maxSize;
  final List<String> _tape = [];
  PaperlessTape({this.maxSize=30});
  void push(String entry){
    _tape.insert(0, entry); // newest first
    if (_tape.length > maxSize) _tape.removeLast();
  }
  List<String> entries() => List.unmodifiable(_tape);
}
```

---

## 4. Конвертации
**Назначение:** перевод между единицами (ft/in ↔ m/mm, gal ↔ L, lb ↔ kg, °F ↔ °C и т.д.).

**Как работают формулы:** стандартные коэффициенты — 1 in = 25.4 mm, 1 ft = 0.3048 m, 1 gal (US) = 3.785411784 L, 1 lb = 0.45359237 kg, °C = (°F − 32) × 5/9.

**Dart: функции конвертаций.**

```dart
double inchesToMm(double inches) => inches * 25.4;
double feetToMeters(double feet) => feet * 0.3048;
double galToLiters(double gal) => gal * 3.785411784;
double lbToKg(double lb) => lb * 0.45359237;
double fToC(double f) => (f - 32) * 5.0 / 9.0;
double cToF(double c) => c * 9.0 / 5.0 + 32.0;
```

---

## 5. Тригонометрические функции и треугольники
**Назначение:** вычисления углов и сторон при монтаже труб (RUN, OFST, TRAV).

**Как работают формулы:**
- `TRAV = sqrt(RUN^2 + OFST^2)` — гипотенуза.
- `angle = atan(OFST / RUN)` — угол в радианах; в градусах `degrees = angle * 180 / pi`.
- При комбинированных задачах (комбинированные отводы) используется последовательность вычислений, как показано в мануале: сначала найти длину, затем использовать другой треугольник для второго угла.

**Dart:**

```dart
import 'dart:math';

double travelFromRunOffset(double runInInches, double offsetInInches) {
  return sqrt(runInInches*runInInches + offsetInInches*offsetInInches);
}

double angleDegFromRunOffset(double runInInches, double offsetInInches) {
  return atan(offsetInInches / runInInches) * 180.0 / pi;
}
```

**Пример:** OFST = 16", RUN = 27" → TRAV = `sqrt(16^2+27^2)=31.375"` (31-3/8"), угол ≈ 30.65°.

---

## 6. Функции труб: материал, тип, размер, данные
**Назначение:** определить OD, ID, толщину стенки, вес на фут, внутреннюю площадь.

**Как работает:** калькулятор хранит таблицу материалов и типов; при выборе материала+типа+номинального размера возвращает свойства. Эти таблицы — статические и берутся из Приложения A.

**Dart — структура таблицы и обращение:**

```dart
class PipeSpec {
  final double nominalInch;
  final double odInch;
  final double idInch;
  final double thkInch;
  final double poundPerFoot;
  final double areaSqInch;
  PipeSpec({
    required this.nominalInch,
    required this.odInch,
    required this.idInch,
    required this.thkInch,
    required this.poundPerFoot,
    required this.areaSqInch
  });
}

// Пример: словарь (в реальном проекте — загрузить JSON из resources)
final Map<String, Map<double, PipeSpec>> pipeDb = {
  'STEEL': {
    3.0: PipeSpec(nominalInch:3, odInch:3.5, idInch:2.9, thkInch:0.3, poundPerFoot:10.2528, areaSqInch:6.605199),
    // добавить другие размеры...
  }
};

PipeSpec? lookupPipe(String material, double nominal) {
  return pipeDb[material]?[nominal];
}
```

---

## 7. Отводы и фитинги (основной блок)
Этот раздел — ключевой. Описание функций, как в мануале, и реализация.

### 7.1 Простой отвод (известный угол)
**Назначение:** зная OFST и угол фитинга (например 45°), найти TRAV и длину для маркировки CUT, а также IARC/CARC/OARC (длины внутренней/центральной/внешней дуг).

**Формулы:**
- TRAV = RUN? На простом отводе, если задан OFST и угол, RUN = OFST / tan(angle) (если RUN неизвестен). Часто мануал показывает OFST и угол → TRAV вычисляется как hypotenuse: TRAV = OFST / sin(angle) (если angle — угловой наклон от центра).
- Уточнять: в практике есть разные определения; общий подход — выразить все через тригонометрию, учитывая радиусы фитинга.

**Примерный Dart:**

```dart
double travelFromOffsetAngle(double offsetInInches, double angleDegrees) {
  final angle = angleDegrees * pi / 180.0;
  return offsetInInches / sin(angle);
}
```

(Это работает, если travel — гипотенуза и offset — противоположный катет для данного угла.)

### 7.2 Простой отвод (неизвестный угол)
Используем TRAV and OFST → angle = atan(OFST/RUN) или if TRAV and OFST given: angle = asin(OFST/TRAV).

```dart
double angleFromOffsetTravel(double offset, double travel){
  return asin(offset / travel) * 180 / pi;
}
```

### 7.3 Длина обрезаемой трубы (CUT)
**Описание:** CUT — это длина детали секции трубы, которую нужно отрезать, чтобы вставить фитинг под определённым углом, с учётом TO (take-out) и GAP.

**Общий алгоритм:**
1. Определить TRAV (полная длина до центра фитинга).
2. Вычесть длину центральной кривой (CARC) / или TO (известное значение) — то что требуется по мануалу.
3. Учесть GAP (зазор) — вычесть GAP.
4. Результат → CUT.

**Dart (алгоритмический пример):**

```dart
double cutLength({
  required double trav, // travel in inches
  required double to,   // take-out (TO) in inches
  required double gap,  // gap in inches
}) {
  // Простая модель: cut = trav - to - gap
  return trav - to - gap;
}
```

> Примечание: реальное поведение калькулятора использует IARC/CARC/OARC, которые зависят от радиуса фитинга (long vs short radius) и номинального размера. Для точного результата нужно таблицу радиусов и формулу дуги: arcLength = radius * angleRad.

### 7.4 Длины дуг (IARC, CARC, OARC)
**Формулы:**
- arcLength = radius * angleRad
- radius зависит от типа фитинга (long/short) и размера трубы.

**Dart:**

```dart
double arcLength(double radiusInInch, double angleDegrees) {
  final angleRad = angleDegrees * pi / 180.0;
  return radiusInInch * angleRad;
}
```

### 7.5 Отвод со смещением (BEND)
**Описание:** смещённый отвод включает смещение (offset), прогон (run) и дополнительную величину — advance/roll. Калькулятор сначала находит LNTH (длину центра) по трём измерениям (offset, run, advance) и затем вычисляет FIT°.

**Алгоритм (упрощённый):**
1. LNTH = sqrt(run^2 + offset^2 + advance^2?) — зависит от того как определены параметры; чаще LNTH = sqrt((run - advance)^2 + offset^2) при перераспределении.
2. FIT° = atan(offset / run) (в градусах)

**Dart (упрощённый):**

```dart
double lengthForOffsetBend(double offset, double run, [double advance=0]) {
  // Упрощение: treat advance as part of run
  final effectiveRun = run - advance;
  return sqrt(effectiveRun*effectiveRun + offset*offset);
}
```

---

## 8. Поток, скорость и падение напора
**Назначение:** вычислять объёмный расход (Q), скорость (V), падение напора (Darcy-Weisbach), число Рейнольдса, и т.д.

### 8.1 Связанные формулы
- Площадь внутреннего сечения: `A = π * (ID/2)^2` (in^2) → в ft^2 или m^2 по необходимости.
- Q (галл/мин) из FPS и area: `Q_gpm = V_fps * A_in2 * 7.48052 / 144`  
  (7.48052 gal/ft^3; перевод in^2->ft^2: divide by 144)
- Скорость `V = Q / A`
- Число Рейнольдса: `Re = (V * D) / nu` (где V м/с, D м, nu кинематическая вязкость м^2/s)
- Darcy-Weisbach: `h_f = f * (L/D) * (V^2 / (2g))` — head loss (м или ft)
- f — коэффициент трения, можно оценить через Swamee-Jain (явный аппрокс):

Swamee-Jain:
`f = 0.25 / (log10( (e/(3.7D)) + (5.74/Re^0.9) ))^2`

### 8.2 Dart: функции расчетов

```dart
import 'dart:math';

// area in square inches, D in inches, V in ft/s
double areaFromIdInch(double idInch) => pi * pow(idInch/2.0, 2.0);

// Q in GPM from V (ft/s) and idInch
double gpmFromVelocity(double vFps, double idInch) {
  final areaIn2 = areaFromIdInch(idInch);
  final areaFt2 = areaIn2 / 144.0;
  final qCubicFtPerSec = vFps * areaFt2;
  final qGpm = qCubicFtPerSec * 448.831; // 1 ft^3/s = 448.831 gpm
  return qGpm;
}

// Reynolds number (using ft/s and inch -> m)
double reynolds(double vFps, double idInch, double nu_m2s) {
  final v = vFps * 0.3048; // m/s
  final d = idInch * 0.0254; // m
  return v * d / nu_m2s;
}

// Swamee-Jain to estimate f
double swameeJain(double eInch, double dInch, double re) {
  final e = eInch * 0.0254;
  final d = dInch * 0.0254;
  final term = (e/(3.7*d)) + (5.74 / pow(re, 0.9));
  final denom = log(term) / ln10;
  return 0.25 / (denom * denom);
}

// Darcy-Weisbach headloss (ft) assuming V in ft/s, L in ft, D in inches
double darcyWeisbachHeadLossFt(double f, double Lft, double Vfps, double Dinch) {
  final g = 32.174; // ft/s^2
  final Dft = Dinch / 12.0;
  return f * (Lft / Dft) * (Vfps * Vfps / (2 * g));
}
```

> Пример: для труб и малых расходов можно получить RE и затем f, затем head loss per feet и total.

---

## 9. Площадь, окружность, объём, вес с наполнением
**Площадь круга:** `A = π * r^2`.  
**Окружность:** `C = 2πr` (или `π * D`).

**Объём цилиндра (трубы):** `V = A_internal * length`.

**Вес наполненной трубы:** `weight_filled_per_ft = pipeWeightPerFt + (fluidDensity * internalVolumePerFt)`  
(где fluidDensity в lb/ft^3)

**Dart:**

```dart
double areaCircleSqInchFromId(double idInch) => pi * pow(idInch/2, 2);
double volumeCubicFeetPerFootFromIdInch(double idInch) {
  final areaIn2 = areaCircleSqInchFromId(idInch);
  final areaFt2 = areaIn2 / 144.0;
  return areaFt2 * 1.0; // per 1 foot length
}
double gallonsPerFootFromIdInch(double idInch) {
  final cuft = volumeCubicFeetPerFootFromIdInch(idInch);
  return cuft * 7.48051945;
}
double filledWeightPerFoot(double pipePoundPerFt, double idInch, double fluidPoundPerGallon) {
  final galPerFt = gallonsPerFootFromIdInch(idInch);
  return pipePoundPerFt + galPerFt * fluidPoundPerGallon;
}
```

---

## 10. Примеры использования и тесты
### Пример: вычисление CUT для простого отводa (реальный рабочий пример)
- Дано: OFST = 10", RUN = 12" (или угол 39.81°), материал нерж.сталь, size 6", GAP=0.
- Результаты по мануалу: TRAV = 15-5/8" (15.625"), CUT = 9-1/8" (9.125"), FIT° = 39.81°.

**Как программно получить:**
1. Парсим входные величины.  
2. Вычисляем TRAV = sqrt(RUN^2 + OFST^2).  
3. Берём TO (IARC/центральная дуга) из таблицы или вычисляем по radius*angleRad.  
4. CUT = TRAV - TO - GAP.

### Пример: поток/скорость
- Ввод: FPS = 5, Area = 1.8 in^2 → GPM = 28.05 (как в мануале).  
  Код: `gpmFromVelocity(5, idEquivalentInch)` с id, дающим area=1.8.

---

## Заключение и рекомендации по внедрению
1. **Табличные данные** (Приложение A) нужно хранить как JSON и загружать в память при старте приложения.  
2. **Юнит-тесты** для каждой функции обязательны: проверять парсинг дробей, trig-углы, вычисления CUT при известных примерах из мануала.  
3. **UI**: ввод фут-дюйм-дробь сделайте с отдельными полями (ft, in, num, den) чтобы избежать ошибок парсинга.  
4. **Параметры материала**: при изменении материала автоматически пересчитывать плотность/шероховатость/коэффициенты (используйте значения из Приложения D для шероховатости).  
5. **Погрешности и числа**: калькулятор оригинала поддерживает 12-значный дисплей; в приложении можно ограничивать вывод знаков и формат дробей.

---

### Файлы и источники
Полный оригинал руководства: локальный PDF, который вы загрузили. fileciteturn0file0

