/// Result of calculation.
class CalculationResult {
  /// Expression that was calculated.
  final String expression;

  /// Result value.
  final double result;

  /// Error message if calculation failed.
  final String? error;

  /// Timestamp when calculation was performed.
  final DateTime timestamp;

  /// Constructor.
  const CalculationResult({
    required this.expression,
    required this.result,
    this.error,
    required this.timestamp,
  });

  /// Check if calculation was successful.
  bool get isSuccess => error == null;

  /// Create successful result.
  factory CalculationResult.success({
    required String expression,
    required double result,
  }) {
    return CalculationResult(
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
    );
  }

  /// Create failed result.
  factory CalculationResult.failure({
    required String expression,
    required String error,
  }) {
    return CalculationResult(
      expression: expression,
      result: 0.0,
      error: error,
      timestamp: DateTime.now(),
    );
  }

  /// Convert to JSON.
  Map<String, dynamic> toJson() {
    return {
      'expression': expression,
      'result': result,
      'error': error,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  /// Create from JSON.
  factory CalculationResult.fromJson(Map<String, dynamic> json) {
    return CalculationResult(
      expression: json['expression'] as String,
      result: (json['result'] as num).toDouble(),
      error: json['error'] as String?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    );
  }
}
