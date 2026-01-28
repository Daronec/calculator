import 'pipe_context.dart';
import 'pipe_result.dart';
import 'result_cycle.dart';

/// {@template to_arc_cycle_factory.class}
/// Фабрика для создания T.O. / ARC Cycle.
///
/// Создаёт ResultCycle с порядком результатов:
/// TO → IARC → CARC → OARC → TO (зацикливание)
///
/// Порядок строго соответствует Pipe Trades Pro.
/// {@endtemplate}
class ToArcCycleFactory {
  /// Построить T.O. / ARC Cycle из PipeContext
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
      PipeResult.takeOut(
        ctx.takeOutInches,
        formatResult?.call(ctx.takeOutInches, 'TO'),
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
