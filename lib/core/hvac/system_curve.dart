/// {@template system_curve.class}
/// Кривая системы вентиляции.
/// 
/// Описывает зависимость потерь давления от расхода воздуха:
/// ΔP_sys(Q) = K · Q²
/// 
/// где:
/// - Q — расход воздуха (м³/с)
/// - ΔP — потери давления (Па)
/// - K — коэффициент системы
/// 
/// Это классическая модель, используемая в HVAC.
/// {@endtemplate}
class SystemCurve {
  /// Коэффициент системы (Па / (м³/с)²)
  final double k;

  /// {@macro system_curve.class}
  const SystemCurve({required this.k});

  /// Получить давление при заданном расходе
  /// 
  /// Формула: ΔP = K · Q²
  double pressureAt(double flow) {
    return k * flow * flow;
  }
}

