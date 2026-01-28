# Deterministic Replay + Time-Travel Debugging

## Главный принцип

> **Replay = воспроизведение решений, а не эффектов**

Мы **НЕ**:

* пересчитываем формулы
* повторяем UI
* симулируем тайминги

Мы **воспроизводим цепочку причин**:

```
Intent → FSM → Effect → Engine → Display
```

---

## Что можно воспроизвести

| Слой               | Replay? | Почему                    |
| ------------------ | ------- | ------------------------- |
| Intent             | ✅       | намерение детерминировано |
| FSM                | ✅       | чистая логика             |
| Effect             | ✅       | дискретные события        |
| Engine             | ✅       | детерминирован            |
| Display projection | ✅       | pure mapping              |
| UI widgets         | ❌       | не цель                   |
| timing / async     | ❌       | запрещено контрактом      |

---

## Audit Trail = вход для Replay

Replay использует `AuditTrail` как вход:

```dart
final replay = ReplayEngine(auditTrail);
final ctx = replay.replay(initial: ReplayContext.initial(auditTrail: auditTrail));
```

---

## ReplayContext

Контекст для воспроизведения:

- `currentState`: Текущее состояние WM
- `lastEngineResult`: Последний результат Engine
- `lastDisplayUpdate`: Последнее обновление Display
- `auditTrail`: Audit Trail для проверки
- `currentEventIndex`: Индекс текущего события

---

## ReplayEngine

### Основные методы

#### `replay(initial)`

Воспроизводит все события из Audit Trail:

```dart
final ctx = replay.replay(initial: ReplayContext.initial(auditTrail: trail));
```

#### `replayUntil(eventIndex)`

Воспроизводит события до указанного индекса (для time-travel):

```dart
final ctx = replay.replayUntil(0); // До первого события
```

#### `snapshotAt(eventIndex)`

Создает снимок состояния на определенном событии:

```dart
final snapshot = replay.snapshotAt(0);
// snapshot.state содержит состояние на момент события
```

#### `verifyCausality(event)`

Проверяет причинность события:

```dart
final isValid = replay.verifyCausality(event);
```

---

## Time-Travel Debugging

### Создание снимка

```dart
final snapshot = replay.snapshotAt(eventIndex);
```

### Просмотр состояния

```dart
print(snapshot.state); // Состояние на момент события
print(snapshot.eventId); // ID события
print(snapshot.eventIndex); // Индекс события
```

### Воспроизведение до определенной точки

```dart
final ctx = replay.replayUntil(eventIndex);
// ctx содержит состояние после обработки событий до eventIndex
```

---

## Контракт Replay

См. `contracts/replay.yaml` для полного описания контракта.

### Инварианты

- **REPLAY_IS_DETERMINISTIC**: Воспроизведение одного и того же Audit Trail должно производить идентичное состояние
- **NO_SIDE_EFFECTS_IN_REPLAY**: Replay не должен выполнять побочные эффекты
- **REPLAY_MUST_MATCH_AUDIT**: Каждый шаг replay должен соответствовать событию в Audit Trail
- **REPLAY_PRESERVES_CAUSALITY**: Replay должен сохранять причинно-следственные связи

---

## Тестирование

См. `test/contract/replay_test.dart` для контрактных тестов.

---

## Почему это ломает целый класс багов

| Баг                  | Раньше | Теперь        |
| -------------------- | ------ | ------------- |
| «Не воспроизводится» | ❌      | ✅ всегда      |
| Race conditions      | ❌      | ❌ запрещены   |
| LLM сломал FSM       | ❌      | ❌ audit ловит |
| Странный UI баг      | ❓      | 🔍 replay     |
| «Работает у меня»    | 💥     | ❌             |

---

## Связка с LLM

Теперь LLM:

* **не может**:
  * менять порядок событий
  * убирать intent
  * вызывать engine мимо WM

Любой патч:

* либо проходит replay-контракт
* либо валится

---

## Использование

```dart
// Создание Audit Trail
final trail = AuditTrail();
trail.record(AuditEvent.intent(...));
trail.record(AuditEvent.effectEmitted(...));

// Replay
final replay = ReplayEngine(trail);
final ctx = replay.replay(initial: ReplayContext.initial(auditTrail: trail));

// Time-travel
final snapshot = replay.snapshotAt(0);
final ctxAtPoint = replay.replayUntil(1);
```

---

## Итог

Ты теперь имеешь:

* 📜 Audit Trail (причины)
* 🔁 Deterministic Replay (воспроизведение)
* ⏪ Time-travel debugging
* 🧠 Contract-verified behavior
* 🤖 LLM-safe execution

Это **уровень систем с повышенной ответственностью** (финансы, авиация, infra).

