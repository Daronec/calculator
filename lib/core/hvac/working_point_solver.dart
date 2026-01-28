import 'equipment/fan_curve.dart';
import 'system_curve.dart';
import 'working_point.dart';

/// {@template working_point_solver.class}
/// Решатель рабочей точки.
/// 
/// Находит точку пересечения кривой вентилятора и кривой системы.
/// Использует численный метод поиска.
/// {@endtemplate}
class WorkingPointSolver {
  /// Найти рабочую точку пересечения кривых
  /// 
  /// Возвращает рабочую точку, если пересечение найдено.
  /// Возвращает null, если кривые не пересекаются.
  /// 
  /// Использует численный поиск с шагом 0.01 м³/с.
  static WorkingPoint? solve({
    required FanCurve fanCurve,
    required SystemCurve systemCurve,
  }) {
    if (fanCurve.points.isEmpty) {
      return null;
    }

    // Находим диапазон расходов
    final minQ = fanCurve.points.first.q;
    final maxQ = fanCurve.points.last.q;

    // Численный поиск пересечения
    const step = 0.01; // м³/с
    const tolerance = 10.0; // Па

    for (double q = minQ; q <= maxQ; q += step) {
      try {
        final fanP = fanCurve.valueAt(q);
        final sysP = systemCurve.pressureAt(q);

        // Проверяем, пересекаются ли кривые
        if ((fanP - sysP).abs() < tolerance) {
          // Найдено пересечение
          return WorkingPoint(q, fanP);
        }

        // Проверяем, пересекли ли кривые (fanP перешёл с большего на меньшее)
        if (q > minQ) {
          final prevQ = q - step;
          final prevFanP = fanCurve.valueAt(prevQ);
          final prevSysP = systemCurve.pressureAt(prevQ);

          // Если кривые пересеклись между точками
          if ((prevFanP > prevSysP && fanP < sysP) ||
              (prevFanP < prevSysP && fanP > sysP)) {
            // Линейная интерполяция для более точного результата
            final t = (prevFanP - prevSysP) /
                ((prevFanP - prevSysP) - (fanP - sysP));
            final interpolatedQ = prevQ + t * step;
            final interpolatedP = fanCurve.valueAt(interpolatedQ);

            return WorkingPoint(interpolatedQ, interpolatedP);
          }
        }
      } catch (e) {
        // Расход вне диапазона кривой - пропускаем
        continue;
      }
    }

    return null;
  }
}

