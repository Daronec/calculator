import '../audit/audit_event.dart';
import '../audit/audit_trail.dart';
import '../calculator_engine.dart';
import '../errors/calculation_error.dart';
import '../../presentation/screens/calculator/wm_state.dart';
import 'replay_context.dart';
import 'replay_snapshot.dart';

/// Replay Engine — детерминированное воспроизведение событий
/// 
/// Replay не пересчитывает формулы и не повторяет UI.
/// Он воспроизводит цепочку причин и проверяет соответствие поведения.
/// 
/// Replay использует те же объекты, что и production, но в controlled режиме.
class ReplayEngine {
  final AuditTrail auditTrail;
  
  ReplayEngine(this.auditTrail);
  
  /// Воспроизвести все события из Audit Trail
  /// 
  /// Возвращает финальный контекст после воспроизведения всех событий.
  ReplayContext replay({
    required ReplayContext initial,
  }) {
    var ctx = initial;
    
    for (int i = 0; i < auditTrail.length; i++) {
      final event = auditTrail.getEventAt(i);
      if (event == null) continue;
      
      ctx = _applyEvent(ctx, event, i);
    }
    
    return ctx;
  }
  
  /// Воспроизвести события до указанного индекса
  /// 
  /// Используется для time-travel debugging.
  ReplayContext replayUntil(int eventIndex) {
    var ctx = ReplayContext.initial(auditTrail: auditTrail);
    
    for (int i = 0; i <= eventIndex && i < auditTrail.length; i++) {
      final event = auditTrail.getEventAt(i);
      if (event == null) continue;
      
      ctx = _applyEvent(ctx, event, i);
    }
    
    return ctx;
  }
  
  /// Создать снимок состояния на определенном событии
  ReplaySnapshot snapshotAt(int eventIndex) {
    final ctx = replayUntil(eventIndex);
    final event = auditTrail.getEventAt(eventIndex);
    
    return ReplaySnapshot(
      state: {
        'currentState': ctx.currentState.toString(),
        'lastEngineResult': ctx.lastEngineResult?.valueSI,
        'lastDisplayUpdate': ctx.lastDisplayUpdate,
      },
      eventIndex: eventIndex,
      eventId: event?.id ?? '',
      timestamp: event?.timestamp ?? DateTime.now(),
    );
  }
  
  /// Применить событие к контексту
  /// 
  /// Replay не выполняет вычисления, а проверяет соответствие поведения.
  ReplayContext _applyEvent(
    ReplayContext ctx,
    AuditEvent event,
    int index,
  ) {
    switch (event.type) {
      case AuditEventType.intent:
        // Intent приводит к переходу состояния FSM
        // Проверяем, что переход соответствует контракту
        return ctx.copyWith(
          currentEventIndex: index,
        );
      
      case AuditEventType.stateTransition:
        // Обновляем состояние согласно переходу
        final toState = event.data['to'] as String?;
        if (toState != null) {
          final newState = _parseState(toState);
          return ctx.copyWith(
            currentState: newState,
            currentEventIndex: index,
          );
        }
        return ctx.copyWith(currentEventIndex: index);
      
      case AuditEventType.effectEmitted:
        // Effect эмитирован - проверяем контракт
        // В реальной реализации здесь можно проверить, что effect правильный
        return ctx.copyWith(
          currentEventIndex: index,
        );
      
      case AuditEventType.engineCall:
        // Engine вызван - проверяем контракт
        // В реальной реализации здесь можно проверить, что вызов правильный
        return ctx.copyWith(
          currentEventIndex: index,
        );
      
      case AuditEventType.engineResult:
        // Engine вернул результат - сохраняем для проверки
        final valueSI = event.data['valueSI'] as double?;
        final isSuccess = event.name == 'SUCCESS';
        final typeName = event.data['type'] as String?;
        final derived = event.data['derived'] as Map<String, dynamic>?;
        final errorMessage = event.data['error'] as String?;
        
        CalculationResult? result;
        
        if (isSuccess && valueSI != null) {
          // Парсим тип расчета
          CalculationType type = CalculationType.simple;
          if (typeName != null) {
            try {
              type = CalculationType.values.firstWhere(
                (t) => t.name == typeName,
                orElse: () => CalculationType.simple,
              );
            } catch (e) {
              type = CalculationType.simple;
            }
          }
          
          result = CalculationResult.success(
            valueSI: valueSI,
            type: type,
            derived: derived?.map((k, v) => MapEntry(k, v as double)) ?? {},
          );
        } else if (errorMessage != null) {
          // Парсим тип расчета для ошибки
          CalculationType type = CalculationType.simple;
          if (typeName != null) {
            try {
              type = CalculationType.values.firstWhere(
                (t) => t.name == typeName,
                orElse: () => CalculationType.simple,
              );
            } catch (e) {
              type = CalculationType.simple;
            }
          }
          
          result = CalculationResult.failure(
            error: CalculationError(errorMessage),
            type: type,
          );
        }
        
        return ctx.copyWith(
          currentEventIndex: index,
          lastEngineResult: result,
        );
      
      case AuditEventType.displayUpdate:
        // Display обновлен - сохраняем для проверки
        return ctx.copyWith(
          currentEventIndex: index,
          lastDisplayUpdate: event.data,
        );
    }
  }
  
  /// Парсинг состояния из строки
  WMState _parseState(String stateName) {
    switch (stateName.toLowerCase()) {
      case 'idle':
        return WMState.idle;
      case 'editing':
        return WMState.editing;
      case 'ready':
        return WMState.ready;
      case 'calculating':
        return WMState.calculating;
      case 'error':
        return WMState.error;
      default:
        return WMState.idle;
    }
  }
  
  /// Проверить причинность события
  /// 
  /// Проверяет, что событие имеет правильную причину согласно контракту.
  bool verifyCausality(AuditEvent event) {
    if (event.causedBy.isEmpty && event.type != AuditEventType.intent) {
      return false; // Orphan event (кроме корневых intent)
    }
    
    final cause = auditTrail.findEventById(event.causedBy);
    if (cause == null && event.causedBy != 'user') {
      return false; // Причина не найдена
    }
    
    // Проверяем правила причинности
    switch (event.type) {
      case AuditEventType.stateTransition:
        // State transition должен быть вызван intent
        // Но может быть вызван и другим stateTransition (цепочка переходов)
        return cause?.type == AuditEventType.intent ||
               cause?.type == AuditEventType.stateTransition;
      
      case AuditEventType.effectEmitted:
        // Effect должен быть вызван intent или stateTransition
        return cause?.type == AuditEventType.intent ||
               cause?.type == AuditEventType.stateTransition;
      
      case AuditEventType.engineCall:
        // Engine call должен быть вызван CALCULATE effect
        return cause?.type == AuditEventType.effectEmitted &&
               (cause?.name.contains('Calculate') ?? false);
      
      case AuditEventType.displayUpdate:
        // Display update должен быть вызван engine result
        return cause?.type == AuditEventType.engineResult;
      
      case AuditEventType.intent:
        // Intent всегда имеет причину 'user'
        return event.causedBy == 'user';
      
      case AuditEventType.engineResult:
        // Engine result должен быть вызван engine call
        return cause?.type == AuditEventType.engineCall;
    }
  }
}

