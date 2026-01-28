import 'fraction_parser.dart';

/// {@template feet_inch_formatter.class}
/// Форматтер для фут-дюйм формата (5′-3½″).
///
/// Правила форматирования (1:1 с Pipe Trades Pro):
/// - Формат: `<feet>′-<inches> <fraction>″`
/// - Дефис между футами и дюймами обязателен
/// - Дробь округляется по FractionResolution
/// - Если дробь = 0 → не показываем
/// - Если inches = 0 и дробь = 0 → `0″`
/// - Символы: `′` для футов, `″` для дюймов
/// {@endtemplate}
class FeetInchFormatter {
  /// Форматирует значение в дюймах в формат фут-дюйм
  ///
  /// [valueInInches] - значение в дюймах
  /// [resolution] - разрешение дроби
  /// [useUnicodeFractions] - использовать ли Unicode символы для дробей (½, ¼, ¾)
  static String format(
    double valueInInches, {
    required FractionResolution resolution,
    bool useUnicodeFractions = false,
  }) {
    if (valueInInches.isNaN || valueInInches.isInfinite) {
      return 'ERROR';
    }

    final totalInches = valueInInches.abs();
    final isNegative = valueInInches < 0;

    // Футы
    final feet = totalInches ~/ 12;
    final inchesRaw = totalInches - (feet * 12);

    // Целые дюймы
    final inches = inchesRaw.floor();
    final frac = inchesRaw - inches;

    final denom = resolution.denom;
    int num = (frac * denom).round();

    int finalFeet = feet;
    int finalInches = inches;

    // Перенос дроби (16/16 → +1 дюйм)
    if (num == denom) {
      finalInches += 1;
      num = 0;
    }

    // Перенос дюймов (12 дюймов → +1 фут)
    if (finalInches == 12) {
      finalFeet += 1;
      finalInches = 0;
    }

    final buffer = StringBuffer();

    // Знак минус (если отрицательное значение)
    if (isNegative) {
      buffer.write('-');
    }

    // Футы
    buffer.write('$finalFeet′');

    // Дефис между футами и дюймами (обязателен)
    buffer.write('-');

    // Дюймы
    buffer.write('$finalInches');

    // Дробь
    if (num != 0) {
      buffer.write(' ');
      if (useUnicodeFractions) {
        buffer.write(_fractionToUnicode(num, denom));
      } else {
        buffer.write('$num/$denom');
      }
    }

    // Символ дюйма
    buffer.write('″');

    return buffer.toString();
  }

  /// Конвертирует дробь в Unicode символ (если доступен)
  ///
  /// Возвращает Unicode символ для распространенных дробей,
  /// иначе возвращает обычную дробь `num/den`.
  static String _fractionToUnicode(int num, int den) {
    const map = {
      '1/2': '½',
      '1/4': '¼',
      '3/4': '¾',
      '1/8': '⅛',
      '3/8': '⅜',
      '5/8': '⅝',
      '7/8': '⅞',
      '1/16': '¹⁄₁₆',
      '3/16': '³⁄₁₆',
      '5/16': '⁵⁄₁₆',
      '7/16': '⁷⁄₁₆',
      '9/16': '⁹⁄₁₆',
      '11/16': '¹¹⁄₁₆',
      '13/16': '¹³⁄₁₆',
      '15/16': '¹⁵⁄₁₆',
    };

    return map['$num/$den'] ?? '$num/$den';
  }

  /// Парсит строку формата фут-дюйм в дюймы
  ///
  /// Поддерживает форматы:
  /// - `5′-3 1/2″`
  /// - `5′-3½″`
  /// - `0′-1/8″`
  /// - `12′-0″`
  static double? parse(String input) {
    try {
      // Очищаем входную строку
      input = input.trim();

      // Проверяем знак минус
      final isNegative = input.startsWith('-');
      if (isNegative) {
        input = input.substring(1);
      }

      // Регулярные выражения для парсинга
      final feetRegex = RegExp(r"(\d+)\s*′");
      final inchesRegex = RegExp(r"(\d+)(?:\s+([\d/½¼¾⅛⅜⅝⅞]+))?\s*″");

      int feet = 0;
      double inches = 0.0;

      // Парсим футы
      final feetMatch = feetRegex.firstMatch(input);
      if (feetMatch != null) {
        feet = int.parse(feetMatch.group(1)!);
      }

      // Парсим дюймы
      final inchesMatch = inchesRegex.firstMatch(input);
      if (inchesMatch != null) {
        inches = double.parse(inchesMatch.group(1)!);

        // Парсим дробь (если есть)
        final fractionStr = inchesMatch.group(2);
        if (fractionStr != null && fractionStr.isNotEmpty) {
          // Пытаемся распарсить Unicode дробь
          final unicodeFraction = _unicodeToFraction(fractionStr);
          if (unicodeFraction != null) {
            inches += unicodeFraction;
          } else {
            // Парсим обычную дробь (например, "1/2")
            final fracMatch = RegExp(r'(\d+)/(\d+)').firstMatch(fractionStr);
            if (fracMatch != null) {
              final num = double.parse(fracMatch.group(1)!);
              final den = double.parse(fracMatch.group(2)!);
              if (den != 0) {
                inches += num / den;
              }
            }
          }
        }
      }

      final totalInches = (feet * 12) + inches;
      return isNegative ? -totalInches : totalInches;
    } catch (e) {
      return null;
    }
  }

  /// Конвертирует Unicode символ дроби в double
  static double? _unicodeToFraction(String unicode) {
    const map = {
      '½': 1 / 2,
      '¼': 1 / 4,
      '¾': 3 / 4,
      '⅛': 1 / 8,
      '⅜': 3 / 8,
      '⅝': 5 / 8,
      '⅞': 7 / 8,
    };

    return map[unicode];
  }
}
