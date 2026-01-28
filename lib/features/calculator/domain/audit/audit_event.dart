/// Тип события в Audit Trail
enum AuditEventType {
  /// Намерение пользователя (Intent)
  intent,
  
  /// Переход состояния FSM
  stateTransition,
  
  /// Эмитированный эффект (Effect)
  effectEmitted,
  
  /// Вызов Engine
  engineCall,
  
  /// Результат Engine
  engineResult,
  
  /// Обновление Display
  displayUpdate,
}

/// Событие в Audit Trail
/// 
/// Audit Trail фиксирует не "что произошло", а "почему и по какому контракту это произошло".
/// Это журнал намерений и следствий, а не debug-лог.
/// 
/// Каждое событие:
/// - имеет тип
/// - имеет причину (causedBy)
/// - связано с контрактом (contractId)
/// - может быть воспроизведено
class AuditEvent {
  /// Тип события
  final AuditEventType type;
  
  /// Имя события (например, 'EQUALS', 'CALCULATE', 'SUCCESS')
  final String name;
  
  /// Данные события (структурированные)
  final Map<String, Object?> data;
  
  /// ID предыдущего события, которое вызвало это событие
  /// Пустая строка для корневых событий (например, 'user')
  final String causedBy;
  
  /// ID контракта, который гарантирует это событие
  final String contractId;
  
  /// Временная метка события
  final DateTime timestamp;
  
  /// Уникальный ID события (для связи causedBy)
  final String id;
  
  const AuditEvent({
    required this.type,
    required this.name,
    required this.data,
    required this.causedBy,
    required this.contractId,
    required this.timestamp,
    required this.id,
  });
  
  /// Создать событие Intent
  factory AuditEvent.intent({
    required String name,
    required Map<String, Object?> data,
    required String contractId,
    String causedBy = 'user',
    String? id,
  }) {
    return AuditEvent(
      type: AuditEventType.intent,
      name: name,
      data: data,
      causedBy: causedBy,
      contractId: contractId,
      timestamp: DateTime.now(),
      id: id ?? _generateId(),
    );
  }
  
  /// Создать событие State Transition
  factory AuditEvent.stateTransition({
    required String fromState,
    required String toState,
    required String intentName,
    required String contractId,
    required String causedBy,
    String? id,
  }) {
    return AuditEvent(
      type: AuditEventType.stateTransition,
      name: '$fromState → $toState',
      data: {
        'from': fromState,
        'to': toState,
        'intent': intentName,
      },
      causedBy: causedBy,
      contractId: contractId,
      timestamp: DateTime.now(),
      id: id ?? _generateId(),
    );
  }
  
  /// Создать событие Effect Emitted
  factory AuditEvent.effectEmitted({
    required String name,
    required Map<String, Object?> data,
    required String contractId,
    required String causedBy,
    String? id,
  }) {
    return AuditEvent(
      type: AuditEventType.effectEmitted,
      name: name,
      data: data,
      causedBy: causedBy,
      contractId: contractId,
      timestamp: DateTime.now(),
      id: id ?? _generateId(),
    );
  }
  
  /// Создать событие Engine Call
  factory AuditEvent.engineCall({
    required Map<String, Object?> data,
    required String contractId,
    required String causedBy,
    String? id,
  }) {
    return AuditEvent(
      type: AuditEventType.engineCall,
      name: 'engine.calculate',
      data: data,
      causedBy: causedBy,
      contractId: contractId,
      timestamp: DateTime.now(),
      id: id ?? _generateId(),
    );
  }
  
  /// Создать событие Engine Result
  factory AuditEvent.engineResult({
    required String name, // 'SUCCESS' или 'FAILURE'
    required Map<String, Object?> data,
    required String contractId,
    required String causedBy,
    String? id,
  }) {
    return AuditEvent(
      type: AuditEventType.engineResult,
      name: name,
      data: data,
      causedBy: causedBy,
      contractId: contractId,
      timestamp: DateTime.now(),
      id: id ?? _generateId(),
    );
  }
  
  /// Создать событие Display Update
  factory AuditEvent.displayUpdate({
    required String name, // 'updateMainResult' или 'showError'
    required Map<String, Object?> data,
    required String contractId,
    required String causedBy,
    String? id,
  }) {
    return AuditEvent(
      type: AuditEventType.displayUpdate,
      name: name,
      data: data,
      causedBy: causedBy,
      contractId: contractId,
      timestamp: DateTime.now(),
      id: id ?? _generateId(),
    );
  }
  
  /// Счетчик для генерации уникальных ID
  static int _idCounter = 0;
  
  /// Генерация уникального ID
  static String _generateId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }
  
  @override
  String toString() {
    return 'AuditEvent($type: $name, contract: $contractId, causedBy: $causedBy)';
  }
}

