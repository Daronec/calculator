import 'package:calc/features/calculator/presentation/screens/calculator/engine/cut_calculator.dart';

/// {@template calculate_cut.class}
/// UseCase для расчёта CUT (Cutback).
///
/// Формула: CUT = TRAV − TO − GAP
/// {@endtemplate}
class CalculateCut {
  /// {@macro calculate_cut.class}
  const CalculateCut();

  /// Рассчитать CUT
  ///
  /// [travelInches] - Travel (TRAV) в дюймах
  /// [takeOutInches] - Take-Out (TO) в дюймах
  /// [gapInches] - Welder's Gap (GAP) в дюймах
  ///
  /// Возвращает CUT в дюймах. Отрицательные значения обрезаются до 0.
  double call({
    required double travelInches,
    required double takeOutInches,
    required double gapInches,
  }) {
    return CutCalculator.calculate(
      travelInches: travelInches,
      takeOutInches: takeOutInches,
      gapInches: gapInches,
    );
  }
}
