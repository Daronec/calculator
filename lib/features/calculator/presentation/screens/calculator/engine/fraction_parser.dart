/// {@template fraction_parser.class}
/// Парсер строительных дробей в double.
///
/// Поддерживает:
/// - `1/2`
/// - `3/8`
/// - `5-3/8`
/// - `5 3/8`
/// - `0/`
/// - `3/` (автозаполнение знаменателя по resolution)
/// {@endtemplate}
class FractionParser {
  /// Парсит строительную дробь в double
  ///
  /// [whole] - целая часть (например, "5")
  /// [numerator] - числитель (например, "3")
  /// [denominator] - знаменатель (например, "8")
  /// [resolution] - разрешение дроби для автозаполнения знаменателя
  static double parse({
    String? whole,
    String? numerator,
    String? denominator,
    required FractionResolution resolution,
  }) {
    final w = double.tryParse(whole ?? '') ?? 0.0;

    final num = double.tryParse(numerator ?? '') ?? 0.0;

    double den;
    if (denominator == null || denominator.isEmpty) {
      // Автозаполнение знаменателя по resolution
      den = resolution.denom.toDouble();
    } else {
      den = double.tryParse(denominator) ?? resolution.denom.toDouble();
    }

    if (den == 0) {
      return w;
    }

    return w + (num / den);
  }
}

/// {@template fraction_resolution.class}
/// Разрешение дроби (минимальный знаменатель).
///
/// Используется для нормализации дробей при парсинге и автозаполнения знаменателя.
/// {@endtemplate}
enum FractionResolution {
  /// 1/2
  r1_2(2),

  /// 1/4
  r1_4(4),

  /// 1/8
  r1_8(8),

  /// 1/16
  r1_16(16),

  /// 1/32
  r1_32(32),

  /// 1/64
  r1_64(64);

  /// Знаменатель дроби
  final int denom;

  const FractionResolution(this.denom);
}
