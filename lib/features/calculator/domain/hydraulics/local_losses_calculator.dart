import 'local_loss.dart';

/// Калькулятор местных потерь давления
/// 
/// Вычисляет суммарный коэффициент местных сопротивлений
/// для расчёта потерь давления на местных сопротивлениях.
class LocalLossesCalculator {
  /// Суммировать коэффициенты местных сопротивлений
  /// 
  /// [losses] - список местных сопротивлений
  /// 
  /// Возвращает сумму всех K-факторов.
  /// Если список пуст, возвращает 0.0.
  static double sumK(List<LocalLoss> losses) {
    return losses.fold(0.0, (sum, loss) => sum + loss.k);
  }

  /// Вычислить потери давления на местных сопротивлениях
  /// 
  /// Формула: ΔP_local = ΣK * (ρ * v² / 2)
  /// где:
  /// - ΣK - сумма всех K-факторов
  /// - ρ - плотность жидкости в кг/м³
  /// - v - скорость потока в м/с
  /// 
  /// [kSum] - сумма всех K-факторов
  /// [density_kgm3] - плотность жидкости в кг/м³
  /// [velocity_ms] - скорость потока в м/с
  /// 
  /// Возвращает потери давления в Па.
  static double calculateLocalLosses({
    required double kSum,
    required double density_kgm3,
    required double velocity_ms,
  }) {
    return kSum * (density_kgm3 * velocity_ms * velocity_ms / 2.0);
  }
}
