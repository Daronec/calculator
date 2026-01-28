import 'dart:math' as math;

/// {@template angle_math.class}
/// Формулы преобразования угла (чистые функции).
///
/// Все вычисления идут от градусов (базовая единица).
/// {@endtemplate}
class AngleMath {
  /// Конвертировать градусы в проценты (уклон)
  ///
  /// Формула: % = tan(deg) × 100
  static double degToPercent(double deg) {
    final radians = deg * math.pi / 180;
    return math.tan(radians) * 100;
  }

  /// Конвертировать проценты в градусы
  ///
  /// Формула: deg = atan(% / 100) × 180 / π
  static double percentToDeg(double percent) {
    return math.atan(percent / 100) * 180 / math.pi;
  }

  /// Конвертировать градусы в дюймы на фут
  ///
  /// Формула: in/ft = tan(deg) × 12
  static double degToInPerFt(double deg) {
    final radians = deg * math.pi / 180;
    return math.tan(radians) * 12;
  }

  /// Конвертировать дюймы на фут в градусы
  ///
  /// Формула: deg = atan(in/ft / 12) × 180 / π
  static double inPerFtToDeg(double inPerFt) {
    return math.atan(inPerFt / 12) * 180 / math.pi;
  }
}
