# UX Guards (Visual Invariants Tests)

## 🎯 Цель

UX-Guards защищают визуальные инварианты от случайных изменений в UI.

Гарантируют, что **никакой будущий рефакторинг или LLM-патч** не сможет:
- положить контекст в Main
- сделать Derived «похожим на результат»
- сломать Conv-UX
- визуально обесценить главный результат

## 🧠 Принцип UX-Guard'ов

> ❗ UX-Guard = тест **контракта отображения**, а не виджета

Мы **НЕ**:
- не сравниваем скриншоты
- не проверяем цвета напрямую
- не привязываемся к layout tree

Мы **ДА**:
- проверяем семантические роли
- проверяем иерархию
- проверяем запреты

## 📋 UX-Инварианты

### UX-1: Main Display Invariant
- Main содержит **ровно одно** числовое значение
- Main **не содержит** контекст (Material, Size, Pipe)
- Main **не содержит** derived значения (Re, f, Regime)

### UX-2: Context Isolation
- Pipe / Input отображаются **только** в Context зоне
- Context **никогда не попадает** в Main

### UX-3: Derived Isolation
- Re / Regime / f отображаются **только** в Derived зоне
- Derived значения read-only
- Derived **никогда не попадают** в Main

### UX-4: Conv Indicator Lifecycle
- Индикатор конвертации виден когда `isConversionMode = true`
- Индикатор не влияет на Main результат
- Индикатор отделён от отображения единиц

### UX-5: Visual Priority
- Main визуально доминирует над Context и Derived
- Main имеет наибольший размер шрифта
- Context и Derived имеют схожий визуальный вес

## 🧪 Запуск тестов

```bash
# Все UX-Guards
flutter test test/ux_guards/

# Конкретный тест
flutter test test/ux_guards/main_display_guard_test.dart
flutter test test/ux_guards/context_guard_test.dart
flutter test test/ux_guards/derived_guard_test.dart
flutter test test/ux_guards/initial_state_guard_test.dart
```

## 📁 Структура

```
test/ux_guards/
├── README.md                    # Этот файл
├── ux_guard_helpers.dart        # Хелперы для извлечения данных
├── main_display_guard_test.dart # UX-1: Main Display Invariant
├── context_guard_test.dart      # UX-2: Context Isolation
├── derived_guard_test.dart      # UX-3: Derived Isolation
└── initial_state_guard_test.dart # UX-4: Initial State
```

## 🔒 LLM RULE

If your change affects display or UI structure:
- ensure all UX-guards still pass
- if not, refuse the patch
- UX-guards are in `test/ux_guards/`

See `ENGINE_RULES.md` for full UX Guards rules.

