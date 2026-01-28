/// {@template working_point.class}
/// Рабочая точка вентилятора.
/// 
/// Точка пересечения кривой вентилятора и кривой системы.
/// {@endtemplate}
class WorkingPoint {
  /// Расход воздуха (м³/с)
  final double flow;

  /// Давление (Па)
  final double pressure;

  /// {@macro working_point.class}
  const WorkingPoint(this.flow, this.pressure);
}

