/// {@template fan_selection_request.class}
/// Требования для подбора вентилятора.
/// 
/// Содержит требуемые параметры:
/// - расход воздуха
/// - требуемое давление
/// {@endtemplate}
class FanSelectionRequest {
  /// Требуемый расход воздуха (м³/с)
  final double requiredFlow;

  /// Требуемое давление (Па)
  final double requiredPressure;

  /// {@macro fan_selection_request.class}
  const FanSelectionRequest({
    required this.requiredFlow,
    required this.requiredPressure,
  });
}

