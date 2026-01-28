import 'package:calc/core/units/unit.dart';
import 'package:calc/features/calculator/domain/calculation/units/physical_quantity_kind.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_physical_kind.dart';

/// {@template calc_context.class}
/// Контекст вычислений калькулятора.
///
/// Хранит информацию о текущем типе физической величины,
/// что позволяет определять допустимые операции.
/// {@endtemplate}
class CalcContext {
  /// Текущий тип физической величины
  PhysicalQuantityKind currentKind = PhysicalQuantityKind.scalar;

  /// Обновить контекст на основе единицы измерения.
  ///
  /// Определяет тип физической величины из единицы измерения
  /// и обновляет [currentKind].
  void updateFromUnit(Unit unit) {
    currentKind = unit.physicalKind;
  }

  /// Сбросить контекст в начальное состояние (scalar).
  ///
  /// Вызывается после вычисления (=), так как результат
  /// не имеет единиц измерения по умолчанию.
  void reset() {
    currentKind = PhysicalQuantityKind.scalar;
  }
}

