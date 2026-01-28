import 'angle_context.dart';
import 'angle_display_mode.dart';
import 'angle_source.dart';
import 'angle_math.dart';

/// {@template angle_fsm.class}
/// FSM для Angle / Slope.
///
/// Циклическое переключение отображения:
/// DEG → % → IN/FT → DEG
///
/// Это не Conv unit и не ResultCycle кнопки —
/// это локальный FSM угла.
/// {@endtemplate}
class AngleFSM {
  /// Текущий режим отображения
  AngleDisplayMode mode = AngleDisplayMode.degree;

  /// Контекст угла (единый источник истины)
  AngleContext? context;

  /// Установка угла (из ввода или расчёта)
  ///
  /// [angleDeg] - угол в градусах
  /// [source] - источник угла
  void setAngle(double angleDeg, AngleSource source) {
    context = AngleContext(
      angleDeg: angleDeg,
      source: source,
    );
    mode = AngleDisplayMode.degree; // Сбрасываем к начальному режиму
  }

  /// Циклическое переключение отображения
  ///
  /// DEG → % → IN/FT → DEG
  void nextMode() {
    if (context == null) {
      return;
    }

    switch (mode) {
      case AngleDisplayMode.degree:
        mode = AngleDisplayMode.percent;
        break;
      case AngleDisplayMode.percent:
        mode = AngleDisplayMode.inchPerFt;
        break;
      case AngleDisplayMode.inchPerFt:
        mode = AngleDisplayMode.degree;
        break;
    }
  }

  /// Текущее значение для дисплея
  ///
  /// Возвращает форматированную строку в зависимости от режима отображения.
  String display() {
    if (context == null) {
      return 'NO ANGLE';
    }

    final deg = context!.angleDeg;

    switch (mode) {
      case AngleDisplayMode.degree:
        return '${deg.toStringAsFixed(2)}°';

      case AngleDisplayMode.percent:
        final p = AngleMath.degToPercent(deg);
        return '${p.toStringAsFixed(2)}%';

      case AngleDisplayMode.inchPerFt:
        final ipf = AngleMath.degToInPerFt(deg);
        return '${ipf.toStringAsFixed(2)} in/ft';
    }
  }

  /// Получить текущий угол в градусах
  double? get angleDegrees => context?.angleDeg;

  /// Проверить, установлен ли угол
  bool get hasAngle => context != null;

  /// Сбросить FSM
  void reset() {
    context = null;
    mode = AngleDisplayMode.degree;
  }
}
