import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';

/// {@template travel_result.class}
/// Результат расчёта Travel.
/// {@endtemplate}
class TravelResult {
  /// Travel (TRAV) в дюймах
  final double travelInches;

  /// Угол фитинга (FIT°) в градусах
  final double angleDegrees;

  /// {@macro travel_result.class}
  const TravelResult({
    required this.travelInches,
    required this.angleDegrees,
  });
}

/// {@template calculate_travel.class}
/// UseCase для расчёта Travel из Run и Offset.
///
/// Формулы:
/// - TRAV = sqrt(RUN² + OFST²)
/// - FIT° = atan(OFST / RUN) × 180 / π
/// {@endtemplate}
class CalculateTravel {
  final IPipeBendService _pipeBendService;

  /// {@macro calculate_travel.class}
  CalculateTravel({required IPipeBendService pipeBendService})
      : _pipeBendService = pipeBendService;

  /// Рассчитать Travel и угол из Run и Offset
  ///
  /// [runInches] - Run в дюймах
  /// [offsetInches] - Offset в дюймах
  ///
  /// Возвращает результат с Travel и углом.
  TravelResult call({
    required double runInches,
    required double offsetInches,
  }) {
    final travel = _pipeBendService.calculateTravelFromRunOffset(
      run: runInches,
      offset: offsetInches,
    );

    final angle = _pipeBendService.calculateAngleFromRunOffset(
      run: runInches,
      offset: offsetInches,
    );

    return TravelResult(
      travelInches: travel,
      angleDegrees: angle,
    );
  }
}
