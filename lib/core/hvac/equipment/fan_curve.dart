/// {@template curve_point.class}
/// Точка на характеристической кривой.
/// {@endtemplate}
class CurvePoint {
  /// Расход воздуха (м³/с)
  final double q;

  /// Значение (давление в Па или мощность в кВт)
  final double value;

  /// {@macro curve_point.class}
  const CurvePoint(this.q, this.value);
}

/// {@template fan_curve.class}
/// Характеристическая кривая вентилятора.
/// 
/// Представляет зависимость давления или мощности от расхода воздуха.
/// Использует линейную интерполяцию между точками.
/// {@endtemplate}
class FanCurve {
  /// Точки кривой: (Q [м³/с], значение [Па] или [кВт])
  final List<CurvePoint> points;

  /// {@macro fan_curve.class}
  const FanCurve(this.points);

  /// Получить значение кривой при заданном расходе
  /// 
  /// Использует линейную интерполяцию между точками.
  /// Выбрасывает [RangeError], если расход вне диапазона кривой.
  double valueAt(double q) {
    if (points.isEmpty) {
      throw StateError('Curve has no points');
    }

    // Если расход меньше минимального
    if (q < points.first.q) {
      throw RangeError('Q ($q) is below curve minimum (${points.first.q})');
    }

    // Если расход больше максимального
    if (q > points.last.q) {
      throw RangeError('Q ($q) is above curve maximum (${points.last.q})');
    }

    // Линейная интерполяция
    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];

      if (q >= a.q && q <= b.q) {
        final t = (q - a.q) / (b.q - a.q);
        return a.value + t * (b.value - a.value);
      }
    }

    // Если попали точно в точку
    return points.firstWhere((p) => p.q == q).value;
  }
}

