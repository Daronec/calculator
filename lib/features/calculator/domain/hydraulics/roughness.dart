/// Абсолютная шероховатость материалов труб
/// 
/// Значения в метрах (SI единицы).
/// Используются для расчёта коэффициента трения
/// по формуле Swamee–Jain (турбулентный режим).
class Roughness {
  /// Сталь (steel) - 0.045 мм = 0.000045 м
  static const double steel = 0.000045;

  /// ПВХ (PVC) - 0.0015 мм = 0.0000015 м
  static const double pvc = 0.0000015;

  /// Медь (copper) - 0.0015 мм = 0.0000015 м
  static const double copper = 0.0000015;

  /// Чугун (cast iron) - 0.26 мм = 0.00026 м
  static const double castIron = 0.00026;

  /// Бетон (concrete) - 0.3 мм = 0.0003 м
  static const double concrete = 0.0003;
}
