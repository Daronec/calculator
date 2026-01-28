# Audit Trail — Доказуемая история решений

## Главная идея

> **Audit Trail фиксирует не "что произошло", а "почему и по какому контракту это произошло".**

Это **журнал намерений и следствий**, а не debug-лог.

---

## Что такое Audit Trail

Audit Trail — это **упорядоченная цепочка событий**:

```
Intent
 → FSM Transition
   → Emitted Effect
     → Engine Call
       → Engine Result
         → Display Projection
```

Каждое звено:

* имеет **тип** (intent, effect, engineCall, etc.)
* имеет **причину** (causedBy — ID предыдущего события)
* связано с **контрактом** (contractId)
* может быть **воспроизведено**

---

## Что Audit Trail НЕ является

❌ не console.log  
❌ не debug print  
❌ не stack trace  
❌ не telemetry  

➡️ Он **детерминирован**, структурирован и проверяем.

---

## Модель данных

### AuditEvent

Каждое событие содержит:

- `type`: Тип события (intent, effectEmitted, engineCall, etc.)
- `name`: Имя события (например, 'EQUALS', 'CALCULATE', 'SUCCESS')
- `data`: Структурированные данные события
- `causedBy`: ID предыдущего события (или 'user' для корневых)
- `contractId`: ID контракта, который гарантирует это событие
- `timestamp`: Временная метка
- `id`: Уникальный ID события

### AuditTrail

- **Append-only**: Только добавление, нет update/delete
- **Детерминирован**: Один вход → один выход
- **Связан с контрактами**: Каждое событие привязано к контракту
- **Может быть воспроизведен**: Используется для replay

---

## Где записывать Audit Events

### WM — Decision Layer

WM записывает **решения**, а не факты:

```dart
audit.record(AuditEvent.intent(
  name: 'EQUALS',
  data: {},
  contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
  causedBy: 'user',
));

audit.record(AuditEvent.effectEmitted(
  name: 'CALCULATE',
  data: {},
  contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
  causedBy: intentEvent.id,
));
```

### Execution Layer — факты

Execution Layer записывает **факты выполнения**:

```dart
audit.record(AuditEvent.engineCall(
  data: {'inputHash': input.hashCode},
  contractId: 'CALCULATE_CALLS_ENGINE_ONCE',
  causedBy: effectEvent.id,
));

audit.record(AuditEvent.engineResult(
  name: 'SUCCESS',
  data: {'valueSI': result.valueSI},
  contractId: 'ENGINE_RETURNS_EXPLICIT_RESULT',
  causedBy: engineCallEvent.id,
));
```

### Display Projection

Display записывает **проекции**:

```dart
audit.record(AuditEvent.displayUpdate(
  name: 'updateMainResult',
  data: {'displayedValue': value, 'unit': unit},
  contractId: 'DISPLAYED_VALUE_EQUALS_ENGINE_OUTPUT',
  causedBy: engineResultEvent.id,
));
```

---

## Контракт Audit Trail

См. `contracts/audit_trail.yaml` для полного описания контракта.

### Инварианты

- **NO_ORPHAN_EVENTS**: Каждое событие должно иметь причину
- **EFFECT_MUST_HAVE_INTENT**: Effect должен быть вызван intent
- **ENGINE_CALL_MUST_HAVE_EFFECT**: Engine call должен быть вызван CALCULATE effect
- **DISPLAY_MUST_HAVE_ENGINE_RESULT**: Display update должен быть вызван engine result
- **EVERY_EVENT_HAS_CONTRACT**: Каждое событие должно быть связано с контрактом
- **APPEND_ONLY**: Audit Trail только добавляет события

---

## Тестирование

См. `test/contract/audit_trail_test.dart` для контрактных тестов.

---

## Использование

```dart
final trail = AuditTrail();

// Запись событий
trail.record(AuditEvent.intent(...));
trail.record(AuditEvent.effectEmitted(...));

// Получение событий
final events = trail.events;
final intentEvents = trail.getEventsByType(AuditEventType.intent);

// Получение цепочки причинности
final chain = trail.getCausalityChain(eventId);
```

---

## Связь с Replay

Audit Trail используется для **Deterministic Replay** — воспроизведения событий для отладки и проверки контрактов.

См. `contracts/replay.yaml` и `test/contract/replay_test.dart`.

