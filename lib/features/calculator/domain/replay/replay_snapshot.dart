/// Снимок состояния для time-travel debugging
/// 
/// Позволяет остановиться на определенном событии и посмотреть состояние системы.
class ReplaySnapshot {
  /// Состояние системы на момент снимка
  final Map<String, dynamic> state;
  
  /// Индекс события в Audit Trail
  final int eventIndex;
  
  /// ID события, на котором сделан снимок
  final String eventId;
  
  /// Временная метка снимка
  final DateTime timestamp;
  
  const ReplaySnapshot({
    required this.state,
    required this.eventIndex,
    required this.eventId,
    required this.timestamp,
  });
  
  @override
  String toString() {
    return 'ReplaySnapshot(index: $eventIndex, eventId: $eventId)';
  }
}

