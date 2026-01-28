import 'pipe_result.dart';
import 'result_cycle.dart';
import 'package:calc/core/units/quantities/flow_rate.dart';
import 'hydraulics.dart';

/// {@template flow_cycle_factory.class}
/// Фабрика для создания Flow Cycle.
///
/// Создаёт ResultCycle с порядком результатов:
/// GPM → CFM → CFS → L/S → M³/S → GPM (зацикливание)
///
/// Порядок строго соответствует Pipe Trades Pro.
/// {@endtemplate}
class FlowCycleFactory {
  /// Построить Flow Cycle из GPM
  ///
  /// [gpm] - поток в галлонах в минуту
  /// [formatResult] - функция форматирования результата (опционально)
  static ResultCycle<PipeResult> build(
    double gpm, {
    String Function(double, String)? formatResult,
  }) {
    // Конвертация между единицами потока
    // 1 GPM = 0.133681 CFM (кубические футы в минуту)
    // 1 GPM = 0.002228 CFS (кубические футы в секунду)
    // 1 GPM = 0.0630902 L/S (литры в секунду)
    // 1 GPM = 0.0000630902 M³/S (кубические метры в секунду)

    final cfm = gpm * 0.133681;
    final cfs = Hydraulics.gpmToCfs(gpm);
    final lps = gpm * 0.0630902;
    final m3s = gpm * 0.0000630902;

    return ResultCycle<PipeResult>([
      PipeResult(
        type: PipeResultType.flow,
        value: gpm,
        unit: FlowRateUnits.gallonPerMinute,
        label: 'GPM',
        displayText: formatResult?.call(gpm, 'GPM'),
      ),
      PipeResult(
        type: PipeResultType.flow,
        value: cfm,
        unit: FlowRateUnits.cubicFootPerMinute,
        label: 'CFM',
        displayText: formatResult?.call(cfm, 'CFM'),
      ),
      PipeResult(
        type: PipeResultType.flow,
        value: cfs,
        unit: FlowRateUnits.cubicFootPerSecond,
        label: 'CFS',
        displayText: formatResult?.call(cfs, 'CFS'),
      ),
      PipeResult(
        type: PipeResultType.flow,
        value: lps,
        unit: FlowRateUnits.literPerSecond,
        label: 'L/S',
        displayText: formatResult?.call(lps, 'L/S'),
      ),
      PipeResult(
        type: PipeResultType.flow,
        value: m3s,
        unit: FlowRateUnits.cubicMeterPerSecond,
        label: 'M³/S',
        displayText: formatResult?.call(m3s, 'M³/S'),
      ),
    ]);
  }
}
