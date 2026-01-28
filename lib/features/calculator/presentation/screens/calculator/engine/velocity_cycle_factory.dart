import 'pipe_result.dart';
import 'result_cycle.dart';
import 'package:calc/core/units/quantities/velocity.dart';

/// {@template velocity_cycle_factory.class}
/// Фабрика для создания Velocity Cycle.
///
/// Создаёт ResultCycle с порядком результатов:
/// FPS → FPM → m/s → FPS (зацикливание)
///
/// Порядок строго соответствует Pipe Trades Pro.
/// {@endtemplate}
class VelocityCycleFactory {
  /// Построить Velocity Cycle из FPS
  ///
  /// [fps] - скорость в футах в секунду
  /// [formatResult] - функция форматирования результата (опционально)
  static ResultCycle<PipeResult> build(
    double fps, {
    String Function(double, String)? formatResult,
  }) {
    // Конвертация между единицами скорости
    // 1 FPS = 60 FPM (футы в минуту)
    // 1 FPS = 0.3048 m/s (метры в секунду)

    final fpm = fps * 60.0;
    final ms = fps * 0.3048;

    return ResultCycle<PipeResult>([
      PipeResult(
        type: PipeResultType.velocity,
        value: fps,
        unit: VelocityUnits.meterPerSecond, // FPS используем как базовую единицу
        label: 'FPS',
        displayText: formatResult?.call(fps, 'FPS'),
      ),
      PipeResult(
        type: PipeResultType.velocity,
        value: fpm,
        unit: VelocityUnits.footPerMinute,
        label: 'FPM',
        displayText: formatResult?.call(fpm, 'FPM'),
      ),
      PipeResult(
        type: PipeResultType.velocity,
        value: ms,
        unit: VelocityUnits.meterPerSecond,
        label: 'M/S',
        displayText: formatResult?.call(ms, 'M/S'),
      ),
    ]);
  }
}
