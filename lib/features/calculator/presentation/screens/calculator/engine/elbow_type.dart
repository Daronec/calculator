/// {@template elbow_type.class}
/// Тип отвода (фитинга).
///
/// Определяет радиус отвода для расчёта TO (Take-Out).
/// {@endtemplate}
enum ElbowType {
  /// Long Radius (LR) - радиус = 1.5 × NPS
  longRadius,

  /// Short Radius (SR) - радиус = 1.0 × NPS
  shortRadius,

  /// Butt Weld (BW) - обычно как LR
  buttWeld,

  /// Forged (FC) - обычно как SR
  forged,
}
