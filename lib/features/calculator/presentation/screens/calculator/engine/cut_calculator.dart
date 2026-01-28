/// {@template cut_calculator.class}
/// Калькулятор для расчёта CUT (Cutback).
///
/// Формула: CUT = TRAV − TO − GAP
///
/// CUT не должен знать ничего о UI, Conv, FSM.
/// Это чистая функция расчёта.
/// {@endtemplate}
class CutCalculator {
  /// Рассчитать CUT
  ///
  /// [travelInches] - Travel (TRAV) в дюймах
  /// [takeOutInches] - Take-Out (TO) в дюймах
  /// [gapInches] - Welder's Gap (GAP) в дюймах
  ///
  /// Возвращает CUT в дюймах. Отрицательные значения обрезаются до 0.
  static double calculate({
    required double travelInches,
    required double takeOutInches,
    required double gapInches,
  }) {
    final cut = travelInches - takeOutInches - gapInches;
    return cut < 0 ? 0.0 : cut;
  }
}
