import 'flow_regime.dart';

/// Определитель режима течения жидкости
/// 
/// Определяет режим течения на основе числа Рейнольдса:
/// - Laminar: Re < 2300
/// - Turbulent: Re ≥ 2300
/// 
/// Transitional режим (2300 ≤ Re ≤ 4000) считается как turbulent
/// согласно инженерной практике.
class FlowRegimeResolver {
  /// Порог перехода от ламинарного к турбулентному режиму
  static const double _reynoldsThreshold = 2300.0;

  /// Определить режим течения по числу Рейнольдса
  /// 
  /// [reynolds] - число Рейнольдса (безразмерное)
  /// 
  /// Возвращает [FlowRegime.laminar] если Re < 2300,
  /// иначе [FlowRegime.turbulent].
  static FlowRegime resolve(double reynolds) {
    if (reynolds < _reynoldsThreshold) {
      return FlowRegime.laminar;
    }
    return FlowRegime.turbulent;
  }
}
