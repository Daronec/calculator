/// {@template hydraulics.class}
/// Вспомогательные формулы для гидравлических расчётов.
///
/// Чистая физика, без UI-логики.
/// {@endtemplate}
class Hydraulics {
  /// Конвертировать GPM в CFS
  ///
  /// 1 GPM = 0.002228 CFS
  static double gpmToCfs(double gpm) => gpm / 448.831;

  /// Конвертировать CFS в GPM
  ///
  /// 1 CFS = 448.831 GPM
  static double cfsToGpm(double cfs) => cfs * 448.831;

  /// Конвертировать Flow в Velocity
  ///
  /// [gpm] - поток в галлонах в минуту
  /// [areaIn2] - площадь сечения в квадратных дюймах
  ///
  /// Возвращает скорость в футах в секунду (FPS)
  static double flowToVelocity(double gpm, double areaIn2) {
    final cfs = gpmToCfs(gpm);
    final areaFt2 = areaIn2 / 144.0; // квадратные дюймы → квадратные футы
    return cfs / areaFt2; // ft/s
  }

  /// Конвертировать Velocity в Flow
  ///
  /// [fps] - скорость в футах в секунду
  /// [areaIn2] - площадь сечения в квадратных дюймах
  ///
  /// Возвращает поток в галлонах в минуту (GPM)
  static double velocityToFlow(double fps, double areaIn2) {
    final areaFt2 = areaIn2 / 144.0; // квадратные дюймы → квадратные футы
    final cfs = fps * areaFt2;
    return cfsToGpm(cfs);
  }
}
