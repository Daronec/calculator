/// {@template physical_context.class}
/// Контекст физических величин (Flow, Velocity, Pressure).
///
/// Единый источник истины для гидравлических расчётов.
/// Создаётся / обновляется при каждом расчёте.
/// НЕ сбрасывается Clear, сбрасывается Clear All.
/// {@endtemplate}
class PhysicalContext {
  /// Flow в GPM (галлонах в минуту)
  double? flowGpm;

  /// Velocity в FPS (футах в секунду)
  double? velocityFps;

  /// Pressure в PSI (фунтах на квадратный дюйм)
  double? pressurePsi;

  /// Площадь сечения в квадратных дюймах
  double? areaIn2;

  /// {@macro physical_context.class}
  PhysicalContext({
    this.flowGpm,
    this.velocityFps,
    this.pressurePsi,
    this.areaIn2,
  });

  /// Очистить контекст
  void clear() {
    flowGpm = null;
    velocityFps = null;
    pressurePsi = null;
    areaIn2 = null;
  }

  /// Проверить, есть ли хотя бы одно значение
  bool get hasAnyValue {
    return flowGpm != null ||
        velocityFps != null ||
        pressurePsi != null ||
        areaIn2 != null;
  }
}
