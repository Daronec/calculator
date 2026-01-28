import 'fraction_parser.dart';

/// {@template fraction_formatter.class}
/// Форматтер double → строительная дробь.
///
/// Правила (как в Pipe Trades Pro):
/// - округление к ближайшей дроби
/// - перенос в целую часть (16/16 → +1)
/// - `0` дробь не показываем
/// - поддержка `1/16`, `1/32`, `1/64`
/// {@endtemplate}
class FractionFormatter {
  /// Форматирует double в строительную дробь
  ///
  /// [value] - значение для форматирования
  /// [resolution] - разрешение дроби
  /// [showZeroWhole] - показывать ли целую часть, если она равна 0
  static String format(
    double value, {
    required FractionResolution resolution,
    bool showZeroWhole = true,
  }) {
    final denom = resolution.denom;

    final whole = value.floor();
    final frac = value - whole;

    int num = (frac * denom).round();

    // Перенос если 16/16 → +1
    int finalWhole = whole.toInt();
    if (num == denom) {
      finalWhole += 1;
      num = 0;
    }

    final buffer = StringBuffer();

    if (finalWhole != 0 || showZeroWhole) {
      buffer.write(finalWhole.toString());
    }

    if (num != 0) {
      if (finalWhole != 0 || showZeroWhole) {
        buffer.write(' ');
      }
      buffer.write('$num/$denom');
    }

    return buffer.toString().trim();
  }

  /// Форматирует double в строительную дробь с упрощением
  ///
  /// Упрощает дробь до минимального знаменателя (например, 2/4 → 1/2)
  static String formatSimplified(
    double value, {
    required FractionResolution resolution,
    bool showZeroWhole = true,
  }) {
    final denom = resolution.denom;

    final whole = value.floor();
    final frac = value - whole;

    int num = (frac * denom).round();

    // Перенос если 16/16 → +1
    int finalWhole = whole.toInt();
    if (num == denom) {
      finalWhole += 1;
      num = 0;
    }

    // Упрощение дроби
    if (num > 0) {
      final gcd = _gcd(num, denom);
      num = num ~/ gcd;
      final simplifiedDenom = denom ~/ gcd;
      
      final buffer = StringBuffer();

      if (finalWhole != 0 || showZeroWhole) {
        buffer.write(finalWhole.toString());
      }

      if (num != 0) {
        if (finalWhole != 0 || showZeroWhole) {
          buffer.write(' ');
        }
        buffer.write('$num/$simplifiedDenom');
      }

      return buffer.toString().trim();
    }

    // Если дробь = 0, возвращаем только целую часть
    return finalWhole.toString();
  }

  /// Вычисляет наибольший общий делитель (НОД)
  static int _gcd(int a, int b) {
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return a;
  }
}
