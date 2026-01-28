import 'result_cycle.dart';
import 'pipe_result.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:calc/core/units/quantities/flow_rate.dart';
import 'package:calc/core/units/quantities/pressure.dart';
import 'package:calc/core/units/quantities/velocity.dart';

/// {@template cycle_builders.class}
/// Билдеры циклов результатов для различных функций.
///
/// Создают ResultCycle для циклирования результатов в режиме Conv + Result Cycle.
/// {@endtemplate}
class CycleBuilders {
  /// Построить цикл для Travel (TRAV → FIT° → IARC → CARC → OARC → TRAV)
  ///
  /// [travel] - значение TRAV в дюймах
  /// [angle] - угол FIT° в градусах
  /// [iarc] - длина внутренней дуги в дюймах
  /// [carc] - длина центральной дуги в дюймах
  /// [oarc] - длина внешней дуги в дюймах
  /// [formatResult] - функция форматирования результата
  static ResultCycle<PipeResult> buildTravelCycle({
    required double travel,
    required double angle,
    required double iarc,
    required double carc,
    required double oarc,
    required String Function(double) formatResult,
  }) {
    return ResultCycle([
      PipeResult.trav(travel, formatResult(travel)),
      PipeResult.fitAngle(angle, '${formatResult(angle)}°'),
      PipeResult.iarc(iarc, formatResult(iarc)),
      PipeResult.carc(carc, formatResult(carc)),
      PipeResult.oarc(oarc, formatResult(oarc)),
    ]);
  }

  /// Построить цикл для Flow (GPM → CFM → CFS → L/S → M³/S → GPM)
  ///
  /// [gpm] - значение в GPM (галлонах в минуту)
  static ResultCycle<UnitValue> buildFlowCycle(double gpm) {
    // Конвертация между единицами потока
    // 1 GPM = 0.133681 CFM (кубические футы в минуту)
    // 1 GPM = 0.002228 CFS (кубические футы в секунду)
    // 1 GPM = 0.0630902 L/S (литры в секунду)
    // 1 GPM = 0.0000630902 M³/S (кубические метры в секунду)

    final cfm = gpm * 0.133681;
    final cfs = gpm * 0.002228;
    final lps = gpm * 0.0630902;
    final m3s = gpm * 0.0000630902;

    return ResultCycle([
      UnitValue(gpm, FlowRateUnits.gallonPerMinute),
      UnitValue(cfm, FlowRateUnits.cubicFootPerMinute),
      UnitValue(cfs, FlowRateUnits.cubicFootPerSecond),
      UnitValue(lps, FlowRateUnits.literPerSecond),
      UnitValue(m3s, FlowRateUnits.cubicMeterPerSecond),
    ]);
  }

  /// Построить цикл для Velocity (FPM → m/min → m/s → FPM)
  ///
  /// [fpm] - значение в FPM (футах в минуту)
  static ResultCycle<UnitValue> buildVelocityCycle(double fpm) {
    // Конвертация между единицами скорости
    // 1 FPM = 0.00508 m/s (метры в секунду)
    // 1 FPM = 0.3048 m/min (метры в минуту)

    final ms = fpm * 0.00508; // FPM → m/s
    final mmin = fpm * 0.3048 / 60.0; // FPM → m/min (через m/s)

    return ResultCycle([
      UnitValue(fpm, VelocityUnits.footPerMinute), // FPM
      UnitValue(mmin, VelocityUnits.meterPerMinute), // m/min
      UnitValue(ms, VelocityUnits.meterPerSecond), // m/s
    ]);
  }

  /// Построить цикл для Pressure (PSI → PSF → inHg → BAR → kPa → PSI)
  ///
  /// [psi] - значение в PSI (фунтах на квадратный дюйм)
  static ResultCycle<UnitValue> buildPressureCycle(double psi) {
    // Конвертация между единицами давления
    // 1 PSI = 144 PSF (фунты на квадратный фут)
    // 1 PSI = 2.03602 inHg (дюймы ртутного столба)
    // 1 PSI = 0.0689476 BAR
    // 1 PSI = 6.89476 kPa (килопаскали)

    final psf = psi * 144.0;
    final inhg = psi * 2.03602;
    final bar = psi * 0.0689476;
    final kpa = psi * 6.89476;

    return ResultCycle([
      UnitValue(psi, PressureUnits.psi),
      UnitValue(psf, PressureUnits.psi), // PSF использует тот же Unit, но значение другое
      UnitValue(inhg, PressureUnits.inchOfMercury),
      UnitValue(bar, PressureUnits.bar),
      UnitValue(kpa, PressureUnits.kilopascal),
    ]);
  }

  /// Построить цикл для Rcl (Recall → Avg → Total → Recall)
  ///
  /// [recallValue] - значение из памяти
  /// [avgValue] - среднее значение (если доступно)
  /// [totalValue] - суммарное значение (если доступно)
  static ResultCycle<String> buildMemoryCycle({
    required String recallValue,
    String? avgValue,
    String? totalValue,
  }) {
    final values = <String>[recallValue];
    if (avgValue != null && avgValue.isNotEmpty) {
      values.add(avgValue);
    }
    if (totalValue != null && totalValue.isNotEmpty) {
      values.add(totalValue);
    }
    return ResultCycle(values);
  }

  /// Построить цикл для TO (Take Out → IARC → CARC → OARC → TO)
  ///
  /// [takeOut] - значение TO в дюймах
  /// [iarc] - длина внутренней дуги в дюймах
  /// [carc] - длина центральной дуги в дюймах
  /// [oarc] - длина внешней дуги в дюймах
  /// [formatResult] - функция форматирования результата
  static ResultCycle<PipeResult> buildTakeOutCycle({
    required double takeOut,
    required double iarc,
    required double carc,
    required double oarc,
    required String Function(double) formatResult,
  }) {
    return ResultCycle([
      PipeResult.takeOut(takeOut, formatResult(takeOut)),
      PipeResult.iarc(iarc, formatResult(iarc)),
      PipeResult.carc(carc, formatResult(carc)),
      PipeResult.oarc(oarc, formatResult(oarc)),
    ]);
  }
}
