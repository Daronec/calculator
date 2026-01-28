import 'audit_event.dart';

/// Audit Trail — журнал намерений и следствий
/// 
/// Audit Trail фиксирует не "что произошло", а "почему и по какому контракту это произошло".
/// Это упорядоченная цепочка событий от Intent до Display.
/// 
/// Свойства:
/// - Append-only (только добавление, нет update/delete)
/// - Детерминирован
/// - Связан с контрактами
/// - Может быть воспроизведен
class AuditTrail {
  final List<AuditEvent> _events = [];
  
  /// Записать событие в trail
  /// 
  /// События добавляются только в конец (append-only).
  void record(AuditEvent event) {
    _events.add(event);
  }
  
  /// Получить все события (read-only)
  List<AuditEvent> get events => List.unmodifiable(_events);
  
  /// Количество событий
  int get length => _events.length;
  
  /// Очистить trail (только для тестов)
  void clear() {
    _events.clear();
  }
  
  /// Получить событие по индексу
  AuditEvent? getEventAt(int index) {
    if (index < 0 || index >= _events.length) {
      return null;
    }
    return _events[index];
  }
  
  /// Найти событие по ID
  AuditEvent? findEventById(String id) {
    try {
      return _events.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }
  
  /// Получить события определенного типа
  List<AuditEvent> getEventsByType(AuditEventType type) {
    return _events.where((e) => e.type == type).toList();
  }
  
  /// Получить события, связанные с определенным контрактом
  List<AuditEvent> getEventsByContract(String contractId) {
    return _events.where((e) => e.contractId == contractId).toList();
  }
  
  /// Получить цепочку событий от корня до указанного события
  /// 
  /// Возвращает все события в цепочке причинности, включая само событие.
  /// Останавливается на 'user' (корневая причина).
  List<AuditEvent> getCausalityChain(String eventId) {
    final chain = <AuditEvent>[];
    var currentId = eventId;
    final visited = <String>{};
    
    // Сначала добавляем само событие
    final startEvent = findEventById(currentId);
    if (startEvent == null) return chain;
    
    chain.add(startEvent);
    currentId = startEvent.causedBy;
    
    // Затем идем вверх по цепочке причин
    while (currentId.isNotEmpty && currentId != 'user') {
      // Защита от циклов
      if (visited.contains(currentId)) break;
      visited.add(currentId);
      
      final event = findEventById(currentId);
      if (event == null) break;
      
      chain.insert(0, event);
      currentId = event.causedBy;
      
      // Защита от бесконечных циклов
      if (chain.length > 100) break;
    }
    
    return chain;
  }
  
  @override
  String toString() {
    return 'AuditTrail(${_events.length} events)';
  }
}

