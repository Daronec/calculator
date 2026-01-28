import 'package:calc/features/calculator/presentation/screens/calculator/engine/to_arc_calculator.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_spec.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/elbow_type.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/to_arc_result.dart';

/// {@template calculate_to_arc.class}
/// UseCase для расчёта TO и дуг.
///
/// Использует ToArcCalculator для вычисления всех дуг отвода.
/// {@endtemplate}
class CalculateToArc {
  /// {@macro calculate_to_arc.class}
  const CalculateToArc();

  /// Рассчитать TO и все дуги
  ///
  /// [pipe] - характеристики трубы
  /// [elbowType] - тип отвода
  /// [angleDeg] - угол в градусах
  ///
  /// Возвращает результат с TO, IARC, CARC, OARC.
  ToArcResult call({
    required PipeSpec pipe,
    required ElbowType elbowType,
    required double angleDeg,
  }) {
    return ToArcCalculator.calculate(
      pipe: pipe,
      elbowType: elbowType,
      angleDeg: angleDeg,
    );
  }
}
