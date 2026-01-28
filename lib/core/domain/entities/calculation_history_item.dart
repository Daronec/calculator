/// Элемент истории вычислений.
class CalculationHistoryItem {
  /// Выражение, которое было вычислено.
  final String expression;

  /// Результат вычисления.
  final String result;

  /// Время выполнения вычисления.
  final DateTime timestamp;

  /// Уникальный идентификатор.
  final String id;

  /// Конструктор.
  const CalculationHistoryItem({
    required this.expression,
    required this.result,
    required this.timestamp,
    required this.id,
  });

  /// Создать новый элемент истории.
  factory CalculationHistoryItem.create({
    required String expression,
    required String result,
  }) {
    return CalculationHistoryItem(
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  /// Конвертировать в JSON.
  Map<String, dynamic> toJson() {
    return {
      'expression': expression,
      'result': result,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'id': id,
    };
  }

  /// Создать из JSON.
  factory CalculationHistoryItem.fromJson(Map<String, dynamic> json) {
    return CalculationHistoryItem(
      expression: json['expression'] as String,
      result: json['result'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      id: json['id'] as String,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalculationHistoryItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
