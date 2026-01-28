import 'package:test/test.dart';
import 'package:calc/features/calculator/domain/audit/audit_event.dart';
import 'package:calc/features/calculator/domain/audit/audit_trail.dart';

/// Контрактные тесты для Audit Trail
/// 
/// Эти тесты проверяют инварианты Audit Trail, определенные в
/// contracts/audit_trail.yaml.
/// 
/// См. contracts/audit_trail.yaml для полного описания контракта.
void main() {
  group('NO_ORPHAN_EVENTS', () {
    test('every event must have a cause', () {
      final trail = AuditTrail();
      
      // Корневое событие (causedBy = 'user' допустимо)
      final intentEvent = AuditEvent.intent(
        name: 'EQUALS',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: 'user',
      );
      trail.record(intentEvent);
      
      // Событие с причиной
      final effectEvent = AuditEvent.effectEmitted(
        name: 'CALCULATE',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: intentEvent.id,
      );
      trail.record(effectEvent);
      
      // Проверяем, что все события имеют причину
      for (final event in trail.events) {
        expect(event.causedBy.isNotEmpty, isTrue,
            reason: 'Event ${event.id} must have a cause');
      }
    });
  });

  group('EFFECT_MUST_HAVE_INTENT', () {
    test('effectEmitted must be caused by intent', () {
      final trail = AuditTrail();
      
      // Intent событие
      final intentEvent = AuditEvent.intent(
        name: 'EQUALS',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: 'user',
      );
      trail.record(intentEvent);
      
      // Effect событие (вызвано intent)
      final effectEvent = AuditEvent.effectEmitted(
        name: 'CALCULATE',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: intentEvent.id,
      );
      trail.record(effectEvent);
      
      // Проверяем, что effect вызван intent
      final effectEvents = trail.getEventsByType(AuditEventType.effectEmitted);
      for (final effect in effectEvents) {
        final cause = trail.findEventById(effect.causedBy);
        expect(cause, isNotNull,
            reason: 'Effect must have a cause');
        expect(cause!.type, equals(AuditEventType.intent),
            reason: 'Effect must be caused by intent');
      }
    });
  });

  group('ENGINE_CALL_MUST_HAVE_EFFECT', () {
    test('engineCall must be caused by CALCULATE effect', () {
      final trail = AuditTrail();
      
      // Intent
      final intentEvent = AuditEvent.intent(
        name: 'EQUALS',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: 'user',
      );
      trail.record(intentEvent);
      
      // Effect CALCULATE
      final effectEvent = AuditEvent.effectEmitted(
        name: 'CALCULATE',
        data: {},
        contractId: 'CALCULATE_CALLS_ENGINE_ONCE',
        causedBy: intentEvent.id,
      );
      trail.record(effectEvent);
      
      // Engine call (вызван effect)
      final engineCallEvent = AuditEvent.engineCall(
        data: {'inputHash': 12345},
        contractId: 'CALCULATE_CALLS_ENGINE_ONCE',
        causedBy: effectEvent.id,
      );
      trail.record(engineCallEvent);
      
      // Проверяем, что engine call вызван CALCULATE effect
      final engineCalls = trail.getEventsByType(AuditEventType.engineCall);
      for (final call in engineCalls) {
        final directCause = trail.findEventById(call.causedBy);
        expect(directCause, isNotNull,
            reason: 'Engine call must have a cause');
        expect(directCause!.type, equals(AuditEventType.effectEmitted),
            reason: 'Engine call must be caused by effect');
        expect(directCause.name, equals('CALCULATE'),
            reason: 'Engine call must be caused by CALCULATE effect');
      }
    });
  });

  group('DISPLAY_MUST_HAVE_ENGINE_RESULT', () {
    test('displayUpdate must be caused by engineResult', () {
      final trail = AuditTrail();
      
      // Intent → Effect → Engine Call → Engine Result
      final intentEvent = AuditEvent.intent(
        name: 'EQUALS',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: 'user',
      );
      trail.record(intentEvent);
      
      final effectEvent = AuditEvent.effectEmitted(
        name: 'CALCULATE',
        data: {},
        contractId: 'CALCULATE_CALLS_ENGINE_ONCE',
        causedBy: intentEvent.id,
      );
      trail.record(effectEvent);
      
      final engineCallEvent = AuditEvent.engineCall(
        data: {'inputHash': 12345},
        contractId: 'CALCULATE_CALLS_ENGINE_ONCE',
        causedBy: effectEvent.id,
      );
      trail.record(engineCallEvent);
      
      final engineResultEvent = AuditEvent.engineResult(
        name: 'SUCCESS',
        data: {'valueSI': 100.0},
        contractId: 'ENGINE_RETURNS_EXPLICIT_RESULT',
        causedBy: engineCallEvent.id,
      );
      trail.record(engineResultEvent);
      
      // Display update (вызван engine result)
      final displayEvent = AuditEvent.displayUpdate(
        name: 'updateMainResult',
        data: {'displayedValue': 100.0, 'unit': 'm'},
        contractId: 'DISPLAYED_VALUE_EQUALS_ENGINE_OUTPUT',
        causedBy: engineResultEvent.id,
      );
      trail.record(displayEvent);
      
      // Проверяем, что display update вызван engine result
      final displayUpdates = trail.getEventsByType(AuditEventType.displayUpdate);
      for (final update in displayUpdates) {
        final cause = trail.findEventById(update.causedBy);
        expect(cause, isNotNull,
            reason: 'Display update must have a cause');
        expect(cause!.type, equals(AuditEventType.engineResult),
            reason: 'Display update must be caused by engine result');
      }
    });
  });

  group('EVERY_EVENT_HAS_CONTRACT', () {
    test('every event must be linked to a contract', () {
      final trail = AuditTrail();
      
      final intentEvent = AuditEvent.intent(
        name: 'EQUALS',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: 'user',
      );
      trail.record(intentEvent);
      
      // Проверяем, что все события имеют contractId
      for (final event in trail.events) {
        expect(event.contractId.isNotEmpty, isTrue,
            reason: 'Event ${event.id} must have a contractId');
      }
    });
  });

  group('APPEND_ONLY', () {
    test('audit trail only appends events', () {
      final trail = AuditTrail();
      
      final event1 = AuditEvent.intent(
        name: 'EQUALS',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: 'user',
      );
      trail.record(event1);
      
      final event2 = AuditEvent.effectEmitted(
        name: 'CALCULATE',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: event1.id,
      );
      trail.record(event2);
      
      // Проверяем, что события добавлены в правильном порядке
      expect(trail.length, equals(2));
      expect(trail.getEventAt(0), equals(event1));
      expect(trail.getEventAt(1), equals(event2));
      
      // Проверяем, что порядок не изменился
      final events = trail.events;
      expect(events[0].id, equals(event1.id));
      expect(events[1].id, equals(event2.id));
    });
  });

  group('Causality Chain', () {
    test('getCausalityChain returns correct chain', () {
      final trail = AuditTrail();
      
      // Создаем цепочку: Intent → Effect → Engine Call → Engine Result
      final intentEvent = AuditEvent.intent(
        name: 'EQUALS',
        data: {},
        contractId: 'EQUALS_TRIGGERS_ONE_CALCULATION',
        causedBy: 'user',
      );
      trail.record(intentEvent);
      
      final effectEvent = AuditEvent.effectEmitted(
        name: 'CALCULATE',
        data: {},
        contractId: 'CALCULATE_CALLS_ENGINE_ONCE',
        causedBy: intentEvent.id,
      );
      trail.record(effectEvent);
      
      final engineCallEvent = AuditEvent.engineCall(
        data: {},
        contractId: 'CALCULATE_CALLS_ENGINE_ONCE',
        causedBy: effectEvent.id,
      );
      trail.record(engineCallEvent);
      
      // Получаем цепочку причинности для engine call
      final chain = trail.getCausalityChain(engineCallEvent.id);
      
      // Цепочка должна содержать: Intent → Effect → Engine Call
      // (но 'user' не включается в цепочку, так как это не событие)
      expect(chain.length, greaterThanOrEqualTo(2),
          reason: 'Causality chain should have at least 2 events');
      
      // Проверяем, что в цепочке есть intent и effect
      final hasIntent = chain.any((e) => e.type == AuditEventType.intent);
      final hasEffect = chain.any((e) => e.type == AuditEventType.effectEmitted);
      final hasEngineCall = chain.any((e) => e.type == AuditEventType.engineCall);
      
      expect(hasIntent, isTrue, reason: 'Chain should contain intent');
      expect(hasEffect, isTrue, reason: 'Chain should contain effect');
      expect(hasEngineCall, isTrue, reason: 'Chain should contain engine call');
    });
  });
}

