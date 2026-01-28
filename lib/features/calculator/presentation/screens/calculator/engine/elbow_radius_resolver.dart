import 'elbow_type.dart';
import 'pipe_spec.dart';

/// {@template elbow_radius_resolver.class}
/// Резолвер радиуса отвода.
///
/// Определяет радиус отвода на основе типа отвода и размера трубы.
/// {@endtemplate}
class ElbowRadiusResolver {
  /// Определить радиус отвода
  ///
  /// [pipe] - характеристики трубы
  /// [type] - тип отвода
  ///
  /// Возвращает радиус в дюймах.
  static double resolve({
    required PipeSpec pipe,
    required ElbowType type,
  }) {
    switch (type) {
      case ElbowType.longRadius:
      case ElbowType.buttWeld:
        // LR и BW: радиус = 1.5 × NPS
        return pipe.npsInch * 1.5;

      case ElbowType.shortRadius:
      case ElbowType.forged:
        // SR и FC: радиус = 1.0 × NPS
        return pipe.npsInch * 1.0;
    }
  }
}
