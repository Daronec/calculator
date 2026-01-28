/// Местное сопротивление (K-factor)
/// 
/// Используется для расчёта потерь давления на местных сопротивлениях
/// (отводы, клапаны, тройники и т.п.).
class LocalLoss {
  /// Название местного сопротивления
  /// 
  /// Примеры: "90° elbow", "ball valve", "tee (through)"
  final String name;

  /// Коэффициент местного сопротивления (безразмерный)
  /// 
  /// Примеры значений:
  /// - 90° elbow (long radius): 0.2–0.3
  /// - ball valve (open): ~0.05
  /// - tee (through): ~0.6
  final double k;

  const LocalLoss({
    required this.name,
    required this.k,
  });
}
