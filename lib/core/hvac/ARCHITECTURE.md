# Архитектура HVAC системы

## 🎯 Принципы

### 1. Композиция калькуляторов
Каждый физический процесс — отдельный Calculator:
- `DuctSectionCalculator` — потери на участке
- `DuctNetworkCalculator` — потери в сети
- `FanSelectionCalculator` — подбор вентилятора
- `AirFlowCalculator` — расход воздуха

### 2. Данные отдельно от логики
- **Данные**: `DuctSection`, `Fan`, `FanCurve`, `DuctNetwork`
- **Логика**: `DuctSectionCalculator`, `FanSelector`

### 3. Pipeline расчётов
```
DuctNetworkCalculator → ΔP
AirFlowCalculator     → Q
↓
FanSelectionRequest
↓
FanSelector
↓
FanCatalogScreen
```

### 4. UI только визуализирует
- `FanCatalogScreen` — показывает результаты `FanSelector`
- `WorkingPointChart` — рисует кривую и точку
- Никаких расчётов в UI

## 🚨 Строгие правила

- ❌ Не хранить сеть в UI
- ❌ Не делать TreeWidget с логикой
- ❌ Не мешать подбор вентилятора и сеть
- ❌ Не тащить UnitValue внутрь мелкой математики
- ❌ Не фильтровать вентиляторы в UI
- ❌ Не хранить кривые в виджетах
- ✅ Сеть = данные
- ✅ Расчёт = calculators
- ✅ Результат = UnitValue
- ✅ Каталог = данные + FanSelector

## 📊 Примеры использования

См. `examples/example_usage.dart` для полного цикла расчёта.

