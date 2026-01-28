import '../../hvac/air_properties.dart';
import '../../hvac/duct_section.dart';

/// {@template duct_section_calculator.class}
/// Калькулятор потерь давления на участке воздуховода.
/// 
/// Формула: ΔP = L × R + Σ(ζ × ρ × v² / 2)
/// где:
/// - L — длина участка (м)
/// - R — гидравлическое сопротивление (Па/м)
/// - ζ — коэффициент местного сопротивления
/// - ρ — плотность воздуха (кг/м³)
/// - v — скорость воздуха (м/с)
/// 
/// Это внутренняя инженерная математика без UnitValue.
/// Units применяются на входе/выходе Calculator'а.
/// {@endtemplate}
class DuctSectionCalculator {
  /// Рассчитать потери давления на участке
  /// 
  /// [section] — участок воздуховода
  /// [airVelocity] — скорость воздуха (м/с)
  /// [air] — свойства воздуха
  /// 
  /// Возвращает потери давления в Па.
  static double pressureLoss(
    DuctSection section,
    double airVelocity,
    AirProperties air,
  ) {
    // Линейные потери: ΔP_линейные = L × R
    final linearLoss = section.length * section.hydraulicResistance;

    // Местные потери: ΔP_местные = Σ(ζ × ρ × v² / 2)
    final localLoss = section.locals.fold<double>(
      0.0,
      (sum, local) {
        final loss = local.zeta * air.density * airVelocity * airVelocity / 2;
        return sum + loss;
      },
    );

    return linearLoss + localLoss;
  }
}

