import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_context.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_spec.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/elbow_type.dart';
import 'package:calc/features/calculator/domain/usecases/pipe/calculate_travel.dart';
import 'package:calc/features/calculator/domain/usecases/pipe/calculate_to_arc.dart';

/// {@template pipe_context_manager.class}
/// Менеджер для управления PipeContext.
///
/// Тонкий application-level координатор:
/// - принимает значения от Controller
/// - вызывает UseCases
/// - обновляет Context
/// - возвращает PipeContext
///
/// ❗ Никакой математики внутри
/// {@endtemplate}
class PipeContextManager {
  /// Текущий контекст
  PipeContext? _context;

  /// UseCase для расчёта Travel
  final CalculateTravel _calculateTravel;

  /// UseCase для расчёта TO/ARC
  final CalculateToArc _calculateToArc;

  /// Зазор сварщика (Welder's Gap) в дюймах
  double storedGapInches = 0.0;

  /// Временное хранилище для Run и Offset (до пересчёта)
  double? _storedRun;
  double? _storedOffset;

  /// {@macro pipe_context_manager.class}
  PipeContextManager({
    required CalculateTravel calculateTravel,
    required CalculateToArc calculateToArc,
  })  : _calculateTravel = calculateTravel,
        _calculateToArc = calculateToArc;

  /// Получить текущий контекст
  PipeContext? get context => _context;

  /// Установить Run
  void setRun(double runInches) {
    _storedRun = runInches;
    _recalculateFromRunOffset();
  }

  /// Установить Offset
  void setOffset(double offsetInches) {
    _storedOffset = offsetInches;
    _recalculateFromRunOffset();
  }

  /// Пересчитать Travel и угол из Run и Offset
  void _recalculateFromRunOffset() {
    if (_storedRun == null || _storedOffset == null) {
      return;
    }

    final result = _calculateTravel(
      runInches: _storedRun!,
      offsetInches: _storedOffset!,
    );

    // Обновляем контекст с новыми значениями
    _context = (_context ?? _emptyContext()).copyWith(
      travelInches: result.travelInches,
      angleDegrees: result.angleDegrees,
    );

    // Пересчитываем TO/ARC, если есть pipe и elbowType
    _recalculateToArc();
  }

  /// Установить PipeSpec
  void setPipeSpec(PipeSpec spec) {
    _context = (_context ?? _emptyContext()).copyWith(
      pipe: spec,
    );
    _recalculateToArc();
  }

  /// Установить ElbowType
  void setElbowType(ElbowType type) {
    _context = (_context ?? _emptyContext()).copyWith(
      elbowType: type,
    );
    _recalculateToArc();
  }

  /// Пересчитать TO/ARC
  void _recalculateToArc() {
    final ctx = _context;
    if (ctx == null ||
        ctx.pipe == null ||
        ctx.elbowType == null) {
      return;
    }

    final toArc = _calculateToArc(
      pipe: ctx.pipe!,
      elbowType: ctx.elbowType!,
      angleDeg: ctx.angleDegrees,
    );

    _context = ctx.copyWith(toArc: toArc);
  }

  /// Сбросить контекст
  void reset() {
    _context = null;
    _storedRun = null;
    _storedOffset = null;
    storedGapInches = 0.0;
  }

  /// Создать пустой контекст
  PipeContext _emptyContext() {
    return PipeContext(
      travelInches: 0.0,
      angleDegrees: 0.0,
      takeOutInches: 0.0,
      iarcInches: 0.0,
      carcInches: 0.0,
      oarcInches: 0.0,
    );
  }
}
