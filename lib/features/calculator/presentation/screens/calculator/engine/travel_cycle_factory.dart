import 'pipe_context.dart';
import 'pipe_result.dart';
import 'result_cycle.dart';

/// {@template travel_cycle_factory.class}
/// Фабрика для создания Travel Cycle.
///
/// Создаёт ResultCycle с порядком результатов:
/// TRAV → FIT° → IARC → CARC → OARC → TRAV (зацикливание)
///
/// Порядок строго соответствует Pipe Trades Pro.
/// {@endtemplate}
class TravelCycleFactory {
  /// Построить Travel Cycle из PipeContext
  ///
  /// [ctx] - контекст расчёта Pipe-функций
  /// [formatResult] - функция форматирования результата (опционально)
  static ResultCycle<PipeResult> build(
    PipeContext ctx, {
    String Function(double, String)? formatResult,
  }) {
    if (!ctx.isValid) {
      throw ArgumentError('PipeContext невалиден: $ctx');
    }

    return ResultCycle<PipeResult>([
      PipeResult.trav(
        ctx.travelInches,
        formatResult?.call(ctx.travelInches, 'TRAV'),
      ),
      PipeResult.fitAngle(
        ctx.angleDegrees,
        formatResult?.call(ctx.angleDegrees, 'FIT°'),
      ),
      PipeResult.iarc(
        ctx.iarcInches,
        formatResult?.call(ctx.iarcInches, 'IARC'),
      ),
      PipeResult.carc(
        ctx.carcInches,
        formatResult?.call(ctx.carcInches, 'CARC'),
      ),
      PipeResult.oarc(
        ctx.oarcInches,
        formatResult?.call(ctx.oarcInches, 'OARC'),
      ),
    ]);
  }
}
