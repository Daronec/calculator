/// Отвод трубы (фитинг)
/// 
/// Единственный источник истины для геометрии отвода - Center Line Radius (CLR).
/// Внутренний и внешний радиусы вычисляются динамически на основе CLR и OD трубы.
class Elbow {
  /// Центральный радиус (CLR - Center Line Radius) в метрах
  final double centerRadius_m;

  /// Угол отвода в радианах
  final double angle_rad;

  const Elbow({
    required this.centerRadius_m,
    required this.angle_rad,
  });

  /// Вычислить длину дуги отвода
  /// Формула: L = R_CLR * θ
  double length() => centerRadius_m * angle_rad;

  /// Вычислить внутренний радиус на основе внешнего диаметра трубы
  /// Формула: innerRadius = centerRadius - (OD / 2)
  double innerRadius(double outerDiameter_m) =>
      centerRadius_m - outerDiameter_m / 2.0;

  /// Вычислить внешний радиус на основе внешнего диаметра трубы
  /// Формула: outerRadius = centerRadius + (OD / 2)
  double outerRadius(double outerDiameter_m) =>
      centerRadius_m + outerDiameter_m / 2.0;

  /// Вычислить длину внутренней дуги (IARC)
  /// Формула: IARC = innerRadius * angle_rad
  double innerArc(double outerDiameter_m) {
    final innerRad = innerRadius(outerDiameter_m);
    return innerRad * angle_rad;
  }

  /// Вычислить длину центральной дуги (CARC)
  /// Формула: CARC = centerRadius * angle_rad
  double centerArc() => centerRadius_m * angle_rad;

  /// Вычислить длину внешней дуги (OARC)
  /// Формула: OARC = outerRadius * angle_rad
  double outerArc(double outerDiameter_m) {
    final outerRad = outerRadius(outerDiameter_m);
    return outerRad * angle_rad;
  }
}
