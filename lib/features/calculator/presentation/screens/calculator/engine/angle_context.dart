import 'angle_source.dart';

/// {@template angle_context.class}
/// Контекст угла (единый источник истины).
///
/// Всегда храним угол в градусах.
/// Остальные формы (%, in/ft) — только отображение.
/// {@endtemplate}
class AngleContext {
  /// Угол в градусах (базовая единица)
  final double angleDeg;

  /// Источник угла
  final AngleSource source;

  /// {@macro angle_context.class}
  const AngleContext({
    required this.angleDeg,
    required this.source,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AngleContext &&
          runtimeType == other.runtimeType &&
          angleDeg == other.angleDeg &&
          source == other.source;

  @override
  int get hashCode => angleDeg.hashCode ^ source.hashCode;
}
