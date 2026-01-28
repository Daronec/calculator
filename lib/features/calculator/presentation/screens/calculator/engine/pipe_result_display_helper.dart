import 'pipe_result.dart';
import 'feet_inch_formatter.dart';
import 'fraction_parser.dart';
import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/dimensionless.dart';

/// {@template pipe_result_display_helper.class}
/// Вспомогательный класс для форматирования PipeResult для отображения.
///
/// Унифицированный вывод результатов Pipe-функций в формате Pipe Trades Pro.
/// {@endtemplate}
class PipeResultDisplayHelper {
  /// Форматировать PipeResult для отображения
  ///
  /// [result] - результат для форматирования
  /// [resolution] - разрешение дроби для форматирования дюймов
  ///
  /// Возвращает форматированную строку для дисплея.
  static String format(PipeResult result, {FractionResolution resolution = FractionResolution.r1_16}) {
    // Если есть готовый displayText, используем его
    if (result.displayText != null && result.displayText!.isNotEmpty) {
      return '${result.label} ${result.displayText}';
    }

    // Форматируем в зависимости от единицы измерения
    if (result.unit.id == LengthUnits.inch.id) {
      // Дюймы → формат фут-дюйм
      final formatted = FeetInchFormatter.format(
        result.value,
        resolution: resolution,
        useUnicodeFractions: false,
      );
      return '${result.label} $formatted';
    }

    if (result.unit.id == DimensionlessUnits.degree.id) {
      // Градусы
      return '${result.label} ${result.value.toStringAsFixed(2)}°';
    }

    // Остальные единицы - просто число
    return '${result.label} ${result.value.toStringAsFixed(3)}';
  }
}
