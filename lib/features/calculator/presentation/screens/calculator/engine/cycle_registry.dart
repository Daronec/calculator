import 'result_cycle.dart';
import 'pipe_result.dart';
import 'pipe_context.dart';
import 'travel_cycle_factory.dart';
import 'to_arc_cycle_factory.dart';
import 'flow_cycle_factory.dart';
import 'velocity_cycle_factory.dart';
import 'pressure_cycle_factory.dart';

/// {@template cycle_registry.class}
/// Реестр циклов результатов для различных функций.
///
/// Registry создаётся при первом расчёте и сбрасывается при Clear All.
/// Используется для циклирования результатов в режиме Conv + Result Cycle.
/// {@endtemplate}
class CycleRegistry {
  /// Цикл для Travel (TRAV → FIT° → IARC → CARC → OARC)
  ResultCycle<PipeResult>? travelCycle;

  /// Цикл для T.O. / ARC (TO → IARC → CARC → OARC)
  ResultCycle<PipeResult>? toArcCycle;

  /// Цикл для Flow (GPM → CFM → CFS → L/S → M³/S)
  ResultCycle<PipeResult>? flowCycle;

  /// Цикл для Velocity (FPS → FPM → m/s)
  ResultCycle<PipeResult>? velocityCycle;

  /// Цикл для Pressure (PSI → PSF → inHg → BAR → kPa)
  ResultCycle<PipeResult>? pressureCycle;

  /// Цикл для Rcl (Recall → Avg → Total)
  ResultCycle<String>? memoryCycle;

  /// Создать Travel Cycle из PipeContext
  ///
  /// [ctx] - контекст расчёта Pipe-функций
  /// [formatResult] - функция форматирования результата (опционально)
  void createTravelCycle(
    PipeContext ctx, {
    String Function(double, String)? formatResult,
  }) {
    travelCycle = TravelCycleFactory.build(ctx, formatResult: formatResult);
  }

  /// Создать T.O. / ARC Cycle из PipeContext
  ///
  /// [ctx] - контекст расчёта Pipe-функций
  /// [formatResult] - функция форматирования результата (опционально)
  void createToArcCycle(
    PipeContext ctx, {
    String Function(double, String)? formatResult,
  }) {
    toArcCycle = ToArcCycleFactory.build(ctx, formatResult: formatResult);
  }

  /// Создать Flow Cycle из GPM
  ///
  /// [gpm] - поток в галлонах в минуту
  /// [formatResult] - функция форматирования результата (опционально)
  void createFlowCycle(
    double gpm, {
    String Function(double, String)? formatResult,
  }) {
    flowCycle = FlowCycleFactory.build(gpm, formatResult: formatResult);
  }

  /// Создать Velocity Cycle из FPS
  ///
  /// [fps] - скорость в футах в секунду
  /// [formatResult] - функция форматирования результата (опционально)
  void createVelocityCycle(
    double fps, {
    String Function(double, String)? formatResult,
  }) {
    velocityCycle =
        VelocityCycleFactory.build(fps, formatResult: formatResult);
  }

  /// Создать Pressure Cycle из PSI
  ///
  /// [psi] - давление в фунтах на квадратный дюйм
  /// [formatResult] - функция форматирования результата (опционально)
  void createPressureCycle(
    double psi, {
    String Function(double, String)? formatResult,
  }) {
    pressureCycle = PressureCycleFactory.build(psi, formatResult: formatResult);
  }

  /// Проверить, есть ли цикл для функции
  bool hasCycle(String functionName) {
    switch (functionName.toLowerCase()) {
      case 'travel':
      case 'trav':
        return travelCycle != null && travelCycle!.hasNext;
      case 'flow':
        return flowCycle != null && flowCycle!.hasNext;
      case 'velocity':
        return velocityCycle != null && velocityCycle!.hasNext;
      case 'pressure':
        return pressureCycle != null && pressureCycle!.hasNext;
      case 'rcl':
      case 'recall':
        return memoryCycle != null && memoryCycle!.hasNext;
      case 'to':
      case 't.o.':
      case 'take out':
      case 'toarc':
        return toArcCycle != null && toArcCycle!.hasNext;
      default:
        return false;
    }
  }

  /// Получить следующий результат из цикла
  dynamic getNext(String functionName) {
    switch (functionName.toLowerCase()) {
      case 'travel':
      case 'trav':
        return travelCycle?.next();
      case 'flow':
        return flowCycle?.next();
      case 'velocity':
        return velocityCycle?.next();
      case 'pressure':
        return pressureCycle?.next();
      case 'rcl':
      case 'recall':
        return memoryCycle?.next();
      case 'to':
      case 't.o.':
      case 'take out':
      case 'toarc':
        return toArcCycle?.next();
      default:
        return null;
    }
  }

  /// Сбросить все циклы (вернуть к началу)
  void resetAll() {
    travelCycle?.reset();
    toArcCycle?.reset();
    flowCycle?.reset();
    velocityCycle?.reset();
    pressureCycle?.reset();
    memoryCycle?.reset();
  }

  /// Очистить все циклы (удалить)
  void clearAll() {
    travelCycle = null;
    toArcCycle = null;
    flowCycle = null;
    velocityCycle = null;
    pressureCycle = null;
    memoryCycle = null;
  }
}
