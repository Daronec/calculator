import 'dart:math' as math;
import 'elbow_type.dart';
import 'pipe_spec.dart';
import 'elbow_radius_resolver.dart';
import 'to_arc_result.dart';

/// {@template to_arc_calculator.class}
/// Калькулятор для расчёта TO и дуг (чистая математика).
///
/// Формула: ARC = R × θ
/// где R — радиус отвода, θ — угол в радианах
/// {@endtemplate}
class ToArcCalculator {
  /// Вычислить длину дуги
  ///
  /// [radiusInch] - радиус в дюймах
  /// [angleDeg] - угол в градусах
  ///
  /// Возвращает длину дуги в дюймах.
  static double arcLength({
    required double radiusInch,
    required double angleDeg,
  }) {
    final radians = angleDeg * math.pi / 180;
    return radiusInch * radians;
  }

  /// Рассчитать TO и все дуги
  ///
  /// [pipe] - характеристики трубы
  /// [elbowType] - тип отвода
  /// [angleDeg] - угол в градусах
  ///
  /// Возвращает результат с TO, IARC, CARC, OARC.
  static ToArcResult calculate({
    required PipeSpec pipe,
    required ElbowType elbowType,
    required double angleDeg,
  }) {
    // Определяем радиус отвода
    final radius = ElbowRadiusResolver.resolve(
      pipe: pipe,
      type: elbowType,
    );

    // Center Arc (TO)
    final centerArc = arcLength(
      radiusInch: radius,
      angleDeg: angleDeg,
    );

    // Inner Arc (IARC)
    final innerRadius = radius - pipe.odInch / 2;
    final innerArc = arcLength(
      radiusInch: innerRadius > 0 ? innerRadius : 0,
      angleDeg: angleDeg,
    );

    // Outer Arc (OARC)
    final outerRadius = radius + pipe.odInch / 2;
    final outerArc = arcLength(
      radiusInch: outerRadius,
      angleDeg: angleDeg,
    );

    return ToArcResult(
      takeOutInch: centerArc,
      iarcInch: innerArc,
      carcInch: centerArc,
      oarcInch: outerArc,
    );
  }
}
