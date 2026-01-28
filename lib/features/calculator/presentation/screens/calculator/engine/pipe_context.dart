import 'pipe_spec.dart';
import 'elbow_type.dart';
import 'to_arc_calculator.dart';
import 'to_arc_result.dart';

/// {@template pipe_context.class}
/// Контекст расчёта Pipe-функций.
///
/// Единый источник данных для Travel Cycle и T.O. / ARC Cycle.
/// Создаётся один раз после расчёта Pipe-функции (Offset + Run, Angle + Offset, и т.д.).
///
/// Все значения хранятся в базовых единицах:
/// - Длины: дюймы
/// - Углы: градусы
/// {@endtemplate}
class PipeContext {
  /// Travel (TRAV) в дюймах
  final double travelInches;

  /// Угол фитинга (FIT°) в градусах
  final double angleDegrees;

  /// Характеристики трубы
  final PipeSpec? pipe;

  /// Тип отвода
  final ElbowType? elbowType;

  /// Результат расчёта TO и дуг (вычисляется автоматически)
  final ToArcResult? _toArc;

  /// Take-Out (TO) в дюймах (для обратной совместимости)
  final double? _takeOutInches;

  /// Inner Arc (IARC) в дюймах (для обратной совместимости)
  final double? _iarcInches;

  /// Center Arc (CARC) в дюймах (для обратной совместимости)
  final double? _carcInches;

  /// Outer Arc (OARC) в дюймах (для обратной совместимости)
  final double? _oarcInches;

  /// {@macro pipe_context.class}
  ///
  /// Для обратной совместимости можно передать значения напрямую через именованные параметры.
  /// Для автоматического расчёта используйте [PipeContext.withToArc].
  const PipeContext({
    required this.travelInches,
    required this.angleDegrees,
    this.pipe,
    this.elbowType,
    ToArcResult? toArc,
    double? takeOutInches,
    double? iarcInches,
    double? carcInches,
    double? oarcInches,
  })  : _toArc = toArc,
        _takeOutInches = takeOutInches,
        _iarcInches = iarcInches,
        _carcInches = carcInches,
        _oarcInches = oarcInches;

  /// Создать PipeContext с автоматическим расчётом TO/ARC
  ///
  /// [travelInches] - Travel в дюймах
  /// [angleDegrees] - угол в градусах
  /// [pipe] - характеристики трубы
  /// [elbowType] - тип отвода
  factory PipeContext.withToArc({
    required double travelInches,
    required double angleDegrees,
    required PipeSpec pipe,
    required ElbowType elbowType,
  }) {
    final toArc = ToArcCalculator.calculate(
      pipe: pipe,
      elbowType: elbowType,
      angleDeg: angleDegrees,
    );

    return PipeContext(
      travelInches: travelInches,
      angleDegrees: angleDegrees,
      pipe: pipe,
      elbowType: elbowType,
      toArc: toArc,
    );
  }

  /// Take-Out (TO) в дюймах
  double get takeOutInches {
    final toArc = _toArc;
    if (toArc != null) {
      return toArc.takeOutInch;
    }
    return _takeOutInches ?? 0.0;
  }

  /// Inner Arc (IARC) в дюймах
  double get iarcInches {
    final toArc = _toArc;
    if (toArc != null) {
      return toArc.iarcInch;
    }
    return _iarcInches ?? 0.0;
  }

  /// Center Arc (CARC) в дюймах
  double get carcInches {
    final toArc = _toArc;
    if (toArc != null) {
      return toArc.carcInch;
    }
    return _carcInches ?? 0.0;
  }

  /// Outer Arc (OARC) в дюймах
  double get oarcInches {
    final toArc = _toArc;
    if (toArc != null) {
      return toArc.oarcInch;
    }
    return _oarcInches ?? 0.0;
  }

  /// Проверить, валиден ли контекст
  bool get isValid {
    return travelInches >= 0 &&
        angleDegrees >= 0 &&
        angleDegrees <= 360 &&
        takeOutInches >= 0 &&
        iarcInches >= 0 &&
        carcInches >= 0 &&
        oarcInches >= 0;
  }

  @override
  String toString() {
    return 'PipeContext('
        'travel=$travelInches", '
        'angle=${angleDegrees}°, '
        'takeOut=$takeOutInches", '
        'iarc=$iarcInches", '
        'carc=$carcInches", '
        'oarc=$oarcInches")';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PipeContext &&
          runtimeType == other.runtimeType &&
          travelInches == other.travelInches &&
          angleDegrees == other.angleDegrees &&
          takeOutInches == other.takeOutInches &&
          iarcInches == other.iarcInches &&
          carcInches == other.carcInches &&
          oarcInches == other.oarcInches;

  @override
  int get hashCode =>
      travelInches.hashCode ^
      angleDegrees.hashCode ^
      takeOutInches.hashCode ^
      iarcInches.hashCode ^
      carcInches.hashCode ^
      oarcInches.hashCode;

  /// Создать копию контекста с обновлёнными значениями
  PipeContext copyWith({
    double? travelInches,
    double? angleDegrees,
    PipeSpec? pipe,
    ElbowType? elbowType,
    ToArcResult? toArc,
    double? takeOutInches,
    double? iarcInches,
    double? carcInches,
    double? oarcInches,
  }) {
    return PipeContext(
      travelInches: travelInches ?? this.travelInches,
      angleDegrees: angleDegrees ?? this.angleDegrees,
      pipe: pipe ?? this.pipe,
      elbowType: elbowType ?? this.elbowType,
      toArc: toArc ?? _toArc,
      takeOutInches: takeOutInches ?? _takeOutInches,
      iarcInches: iarcInches ?? _iarcInches,
      carcInches: carcInches ?? _carcInches,
      oarcInches: oarcInches ?? _oarcInches,
    );
  }
}
