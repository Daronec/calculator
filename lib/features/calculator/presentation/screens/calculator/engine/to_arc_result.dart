/// {@template to_arc_result.class}
/// Результат расчёта TO и дуг.
///
/// Содержит все дуги для отвода:
/// - TO (Take-Out) = Center Arc
/// - IARC (Inner Arc)
/// - CARC (Center Arc)
/// - OARC (Outer Arc)
/// {@endtemplate}
class ToArcResult {
  /// Take-Out (TO) в дюймах (равен Center Arc)
  final double takeOutInch;

  /// Inner Arc (IARC) в дюймах
  final double iarcInch;

  /// Center Arc (CARC) в дюймах
  final double carcInch;

  /// Outer Arc (OARC) в дюймах
  final double oarcInch;

  /// {@macro to_arc_result.class}
  const ToArcResult({
    required this.takeOutInch,
    required this.iarcInch,
    required this.carcInch,
    required this.oarcInch,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ToArcResult &&
          runtimeType == other.runtimeType &&
          takeOutInch == other.takeOutInch &&
          iarcInch == other.iarcInch &&
          carcInch == other.carcInch &&
          oarcInch == other.oarcInch;

  @override
  int get hashCode =>
      takeOutInch.hashCode ^
      iarcInch.hashCode ^
      carcInch.hashCode ^
      oarcInch.hashCode;
}
