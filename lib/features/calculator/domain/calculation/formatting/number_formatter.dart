import 'package:calc/features/calculator/domain/calculation/input/display_mode.dart';

/// {@template number_formatter.class}
/// Форматирование чисел для отображения.
///
/// Поддерживает различные режимы отображения:
/// - десятичное
/// - инженерные дроби
/// - составные единицы (Feet-Inch)
///
/// Все вычисления всегда в double, форматирование только для UI.
/// {@endtemplate}
class NumberFormatter {
  /// Форматировать число в зависимости от режима отображения
  static String format(double value, DisplayMode mode) {
    switch (mode) {
      case DisplayMode.decimal:
        return formatDecimal(value);
      case DisplayMode.fraction:
        return formatFraction(value);
      case DisplayMode.feetInch:
        return formatFeetInch(value);
    }
  }

  /// Форматировать как десятичное число
  static String formatDecimal(double value) {
    // Убираем лишние нули после запятой
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(4).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  /// Форматировать как инженерную дробь
  ///
  /// [maxDen] - максимальный знаменатель для поиска наилучшего приближения
  static String formatFraction(double value, {int maxDen = 16}) {
    final whole = value.floor();
    final frac = value - whole;

    if (frac == 0) {
      return whole.toString();
    }

    int bestN = 0;
    int bestD = 1;
    double bestErr = double.infinity;

    // Ищем наилучшее приближение дроби
    for (int d = 2; d <= maxDen; d++) {
      final n = (frac * d).round();
      if (n < 0 || n > d) continue;

      final err = (frac - n / d).abs();
      if (err < bestErr) {
        bestErr = err;
        bestN = n;
        bestD = d;
      }
    }

    // Если ошибка слишком большая, используем десятичное представление
    if (bestErr > 0.01) {
      return formatDecimal(value);
    }

    if (bestN == 0) {
      return whole.toString();
    }

    // Упрощаем дробь (НОД)
    final gcd = _gcd(bestN, bestD);
    final simplifiedN = bestN ~/ gcd;
    final simplifiedD = bestD ~/ gcd;

    if (whole == 0) {
      return '$simplifiedN/$simplifiedD';
    }
    return '$whole $simplifiedN/$simplifiedD';
  }

  /// Форматировать как составные единицы (Feet-Inch)
  static String formatFeetInch(double meters) {
    final totalInches = meters / 0.0254; // Конвертируем метры в дюймы
    final feet = totalInches ~/ 12;
    final inches = totalInches - feet * 12;

    // Если дюймы равны нулю (с учетом погрешности округления), показываем только футы
    if (inches.abs() < 0.001) {
      return "$feet′";
    }
    // Если дюймы целые, показываем без десятичных знаков
    if (inches % 1 < 0.001) {
      return "$feet′ ${inches.toInt()}″";
    }
    // Иначе показываем с двумя знаками после запятой
    return "$feet′ ${inches.toStringAsFixed(2)}″";
  }

  /// Найти наибольший общий делитель (НОД)
  static int _gcd(int a, int b) {
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return a;
  }
}

