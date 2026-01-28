import 'dart:math' as math;
import 'flow_regime.dart';

/// Расчёт коэффициента трения (friction factor)
/// 
/// Поддерживает два режима течения:
/// - Ламинарный: f = 64 / Re
/// - Турбулентный: Swamee–Jain формула
class FrictionFactor {
  /// Рассчитать коэффициент трения
  /// 
  /// [reynolds] - число Рейнольдса (безразмерное)
  /// [diameter_m] - диаметр трубы в метрах
  /// [roughness_m] - абсолютная шероховатость в метрах
  /// [regime] - режим течения (laminar или turbulent)
  /// 
  /// Возвращает коэффициент трения (безразмерный).
  static double calculate({
    required double reynolds,
    required double diameter_m,
    required double roughness_m,
    required FlowRegime regime,
  }) {
    if (regime == FlowRegime.laminar) {
      // Ламинарный режим: f = 64 / Re
      return 64.0 / reynolds;
    }

    // Турбулентный режим: Swamee–Jain формула
    // f = 0.25 / [log10(ε/(3.7D) + 5.74/Re^0.9)]^2
    final term1 = roughness_m / (3.7 * diameter_m);
    final term2 = 5.74 / math.pow(reynolds, 0.9);

    final logArgument = term1 + term2;
    final log10Value = math.log(logArgument) / math.ln10;
    final denominator = math.pow(log10Value, 2);

    return 0.25 / denominator;
  }
}
