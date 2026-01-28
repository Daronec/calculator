import 'pipe_result.dart';
import 'result_cycle.dart';
import 'package:calc/core/units/quantities/pressure.dart';

/// {@template pressure_cycle_factory.class}
/// Фабрика для создания Pressure Cycle.
///
/// Создаёт ResultCycle с порядком результатов:
/// PSI → PSF → inHg → BAR → kPa → PSI (зацикливание)
///
/// Порядок строго соответствует Pipe Trades Pro.
/// {@endtemplate}
class PressureCycleFactory {
  /// Построить Pressure Cycle из PSI
  ///
  /// [psi] - давление в фунтах на квадратный дюйм
  /// [formatResult] - функция форматирования результата (опционально)
  static ResultCycle<PipeResult> build(
    double psi, {
    String Function(double, String)? formatResult,
  }) {
    // Конвертация между единицами давления
    // 1 PSI = 144 PSF (фунты на квадратный фут)
    // 1 PSI = 2.03602 inHg (дюймы ртутного столба)
    // 1 PSI = 0.0689476 BAR
    // 1 PSI = 6.89476 kPa (килопаскали)

    final psf = psi * 144.0;
    final inhg = psi * 2.03602;
    final bar = psi * 0.0689476;
    final kpa = psi * 6.89476;

    return ResultCycle<PipeResult>([
      PipeResult(
        type: PipeResultType.pressure,
        value: psi,
        unit: PressureUnits.psi,
        label: 'PSI',
        displayText: formatResult?.call(psi, 'PSI'),
      ),
      PipeResult(
        type: PipeResultType.pressure,
        value: psf,
        unit: PressureUnits.psi, // PSF использует тот же Unit, но значение другое
        label: 'PSF',
        displayText: formatResult?.call(psf, 'PSF'),
      ),
      PipeResult(
        type: PipeResultType.pressure,
        value: inhg,
        unit: PressureUnits.inchOfMercury,
        label: 'INHG',
        displayText: formatResult?.call(inhg, 'INHG'),
      ),
      PipeResult(
        type: PipeResultType.pressure,
        value: bar,
        unit: PressureUnits.bar,
        label: 'BAR',
        displayText: formatResult?.call(bar, 'BAR'),
      ),
      PipeResult(
        type: PipeResultType.pressure,
        value: kpa,
        unit: PressureUnits.kilopascal,
        label: 'KPA',
        displayText: formatResult?.call(kpa, 'KPA'),
      ),
    ]);
  }
}
