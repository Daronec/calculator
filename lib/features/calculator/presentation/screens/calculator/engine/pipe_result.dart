import 'package:calc/core/units/unit.dart';
import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/dimensionless.dart';

/// {@template pipe_result.class}
/// Результат расчёта для Pipe-функций.
///
/// Используется в ResultCycle для циклирования результатов
/// (TRAV → FIT° → IARC → CARC → OARC).
///
/// PipeResult — чистый DTO. Он ничего не считает, только переносит данные в UI.
/// {@endtemplate}
class PipeResult {
  /// Тип результата
  final PipeResultType type;

  /// Значение результата (ВСЕГДА в базовых единицах: дюймы / градусы)
  final double value;

  /// Единица измерения для отображения
  final Unit unit;

  /// Метка для отображения ("TRAV", "FIT°", "IARC", ...)
  final String label;

  /// Форматированная строка для отображения (опционально, для кэширования)
  final String? displayText;

  /// {@macro pipe_result.class}
  const PipeResult({
    required this.type,
    required this.value,
    required this.unit,
    required this.label,
    this.displayText,
  });

  /// Создать результат TRAV (Travel)
  factory PipeResult.trav(double valueInches, [String? formatted]) {
    return PipeResult(
      type: PipeResultType.travel,
      value: valueInches,
      unit: LengthUnits.inch,
      label: 'TRAV',
      displayText: formatted,
    );
  }

  /// Создать результат FIT° (Fitting Angle)
  factory PipeResult.fitAngle(double valueDegrees, [String? formatted]) {
    return PipeResult(
      type: PipeResultType.angle,
      value: valueDegrees,
      unit: DimensionlessUnits.degree,
      label: 'FIT°',
      displayText: formatted,
    );
  }

  /// Создать результат IARC (Inner Arc)
  factory PipeResult.iarc(double valueInches, [String? formatted]) {
    return PipeResult(
      type: PipeResultType.iarc,
      value: valueInches,
      unit: LengthUnits.inch,
      label: 'IARC',
      displayText: formatted,
    );
  }

  /// Создать результат CARC (Center Arc)
  factory PipeResult.carc(double valueInches, [String? formatted]) {
    return PipeResult(
      type: PipeResultType.carc,
      value: valueInches,
      unit: LengthUnits.inch,
      label: 'CARC',
      displayText: formatted,
    );
  }

  /// Создать результат OARC (Outer Arc)
  factory PipeResult.oarc(double valueInches, [String? formatted]) {
    return PipeResult(
      type: PipeResultType.oarc,
      value: valueInches,
      unit: LengthUnits.inch,
      label: 'OARC',
      displayText: formatted,
    );
  }

  /// Создать результат TO (Take Out)
  factory PipeResult.takeOut(double valueInches, [String? formatted]) {
    return PipeResult(
      type: PipeResultType.takeOut,
      value: valueInches,
      unit: LengthUnits.inch,
      label: 'TO',
      displayText: formatted,
    );
  }

  /// Создать результат CUT (Cutback)
  factory PipeResult.cut(double valueInches, [String? formatted]) {
    return PipeResult(
      type: PipeResultType.cut,
      value: valueInches,
      unit: LengthUnits.inch,
      label: 'CUT',
      displayText: formatted,
    );
  }

  @override
  String toString() => displayText ?? '$label $value';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PipeResult &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          value == other.value;

  @override
  int get hashCode => type.hashCode ^ value.hashCode;
}

/// {@template pipe_result_type.class}
/// Тип результата Pipe-функции.
/// {@endtemplate}
enum PipeResultType {
  /// Travel (TRAV)
  travel,

  /// Fitting Angle (FIT°)
  angle,

  /// Take Out (TO)
  takeOut,

  /// Inner Arc (IARC)
  iarc,

  /// Center Arc (CARC)
  carc,

  /// Outer Arc (OARC)
  oarc,

  /// Cutback (CUT)
  cut,

  /// Flow (GPM, CFM, CFS, L/S, M³/S)
  flow,

  /// Velocity (FPS, FPM, m/s)
  velocity,

  /// Pressure (PSI, PSF, inHg, BAR, kPa)
  pressure,
}
