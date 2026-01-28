import '../audit/audit_trail.dart';
import '../calculator_engine.dart';
import '../../presentation/screens/calculator/wm_state.dart';

/// Контекст для детерминированного воспроизведения
/// 
/// Replay использует те же объекты, что и production, но в controlled режиме.
/// Replay не пересчитывает, а проверяет соответствие поведения.
class ReplayContext {
  /// Текущее состояние WM
  WMState currentState;
  
  /// Последний результат Engine (для проверки)
  CalculationResult? lastEngineResult;
  
  /// Последнее обновление Display (для проверки)
  Map<String, dynamic>? lastDisplayUpdate;
  
  /// Audit Trail для проверки
  final AuditTrail auditTrail;
  
  /// Индекс текущего события
  int currentEventIndex;
  
  ReplayContext({
    required this.currentState,
    required this.auditTrail,
    this.currentEventIndex = 0,
    this.lastEngineResult,
    this.lastDisplayUpdate,
  });
  
  /// Создать начальный контекст
  factory ReplayContext.initial({
    required AuditTrail auditTrail,
  }) {
    return ReplayContext(
      currentState: WMState.idle,
      auditTrail: auditTrail,
      currentEventIndex: 0,
    );
  }
  
  /// Создать копию контекста (для time-travel)
  ReplayContext copyWith({
    WMState? currentState,
    CalculationResult? lastEngineResult,
    Map<String, dynamic>? lastDisplayUpdate,
    int? currentEventIndex,
  }) {
    return ReplayContext(
      currentState: currentState ?? this.currentState,
      auditTrail: auditTrail,
      currentEventIndex: currentEventIndex ?? this.currentEventIndex,
      lastEngineResult: lastEngineResult ?? this.lastEngineResult,
      lastDisplayUpdate: lastDisplayUpdate ?? this.lastDisplayUpdate,
    );
  }
  
  @override
  String toString() {
    return 'ReplayContext(state: $currentState, eventIndex: $currentEventIndex)';
  }
}

