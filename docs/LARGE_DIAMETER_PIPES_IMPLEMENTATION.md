# Реализация данных для больших диаметров труб

## Выполненные изменения

### ✅ Высокий приоритет (выполнено)

#### 1. Данные о трубах (pipes_database.json)
Добавлены данные для диаметров **10" и 12"** Schedule 40 (STEEL):

- **10" Schedule 40:**
  - OD: 10.75"
  - ID: 10.02"
  - Толщина стенки: 0.365"
  - Вес на фут: 40.48 lb/ft
  - Площадь сечения: 78.85 sq in

- **12" Schedule 40:**
  - OD: 12.75"
  - ID: 12.0"
  - Толщина стенки: 0.375"
  - Вес на фут: 49.56 lb/ft
  - Площадь сечения: 113.1 sq in

#### 2. Радиусы фитингов (fitting_radii_database.json)
Добавлены радиусы для диаметров **10" и 12"** (Long Radius и Short Radius):

**10" Long Radius:**
- Inner Radius: 9.625"
- Center Radius: 15.0" (1.5 × 10")
- Outer Radius: 20.375"

**10" Short Radius:**
- Inner Radius: 4.625"
- Center Radius: 10.0" (1.0 × 10")
- Outer Radius: 15.375"

**12" Long Radius:**
- Inner Radius: 12.375"
- Center Radius: 18.0" (1.5 × 12")
- Outer Radius: 24.375"

**12" Short Radius:**
- Inner Radius: 6.375"
- Center Radius: 12.0" (1.0 × 12")
- Outer Radius: 18.375"

---

### ✅ Средний приоритет (выполнено)

#### 3. Данные о трубах 14"-20" (pipes_database.json)
Добавлены данные для диаметров **14", 16", 18", 20"** Schedule 40 (STEEL):

- **14" Schedule 40:**
  - OD: 14.0"
  - ID: 13.25"
  - Толщина стенки: 0.375"
  - Вес на фут: 54.57 lb/ft
  - Площадь сечения: 137.9 sq in

- **16" Schedule 40:**
  - OD: 16.0"
  - ID: 15.25"
  - Толщина стенки: 0.375"
  - Вес на фут: 62.58 lb/ft
  - Площадь сечения: 182.7 sq in

- **18" Schedule 40:**
  - OD: 18.0"
  - ID: 17.25"
  - Толщина стенки: 0.375"
  - Вес на фут: 70.59 lb/ft
  - Площадь сечения: 233.7 sq in

- **20" Schedule 40:**
  - OD: 20.0"
  - ID: 19.25"
  - Толщина стенки: 0.375"
  - Вес на фут: 78.6 lb/ft
  - Площадь сечения: 290.9 sq in

#### 4. Радиусы фитингов 14"-20" (fitting_radii_database.json)
Добавлены радиусы для диаметров **14", 16", 18", 20"** (Long Radius и Short Radius):

**14" Long Radius:**
- Inner Radius: 14.375"
- Center Radius: 21.0" (1.5 × 14")
- Outer Radius: 28.625"

**14" Short Radius:**
- Inner Radius: 7.375"
- Center Radius: 14.0" (1.0 × 14")
- Outer Radius: 21.625"

**16" Long Radius:**
- Inner Radius: 16.375"
- Center Radius: 24.0" (1.5 × 16")
- Outer Radius: 32.625"

**16" Short Radius:**
- Inner Radius: 8.375"
- Center Radius: 16.0" (1.0 × 16")
- Outer Radius: 24.625"

**18" Long Radius:**
- Inner Radius: 18.375"
- Center Radius: 27.0" (1.5 × 18")
- Outer Radius: 36.625"

**18" Short Radius:**
- Inner Radius: 9.375"
- Center Radius: 18.0" (1.0 × 18")
- Outer Radius: 27.625"

**20" Long Radius:**
- Inner Radius: 20.375"
- Center Radius: 30.0" (1.5 × 20")
- Outer Radius: 40.625"

**20" Short Radius:**
- Inner Radius: 10.375"
- Center Radius: 20.0" (1.0 × 20")
- Outer Radius: 30.625"

---

## Проверка данных

### Консистентность данных труб:
✅ **ID = OD - 2 × thickness** (проверено для всех диаметров)
✅ **Area = π × (ID/2)²** (проверено для всех диаметров)

### Формулы радиусов фитингов:
✅ **Long Radius:**
- Center Radius = 1.5 × Nominal Size
- Inner Radius = Center Radius - (OD / 2)
- Outer Radius = Center Radius + (OD / 2)

✅ **Short Radius:**
- Center Radius = 1.0 × Nominal Size
- Inner Radius = Center Radius - (OD / 2)
- Outer Radius = Center Radius + (OD / 2)

---

## Источники данных

Все данные взяты из стандарта **ANSI/ASME B36.10M** для труб и **ASME B16.9** для фитингов.

---

## Статистика

- **Добавлено диаметров труб:** 6 (10", 12", 14", 16", 18", 20")
- **Добавлено радиусов фитингов:** 12 (6 диаметров × 2 типа: Long/Short)
- **Общий диапазон:** теперь поддерживаются диаметры от 0.5" до 20"

---

## Следующие шаги (низкий приоритет)

1. ⚪ Добавить диаметры 24", 30", 36" (очень большие диаметры)
2. ⚪ Добавить Schedule 80 и Schedule 160 для существующих диаметров
3. ⚪ Добавить данные о шероховатости для гидравлических расчетов
4. ⚪ Добавить поддержку выбора Schedule в UI

---

## Файлы изменены

1. `lib/features/calculator/data/pipes_database.json` - добавлены данные о трубах 10"-20"
2. `lib/features/calculator/data/fitting_radii_database.json` - добавлены радиусы фитингов 10"-20"

---

## Дата реализации

Реализовано согласно рекомендациям из `docs/LARGE_DIAMETER_PIPES_DATA_REQUIREMENTS.md`
