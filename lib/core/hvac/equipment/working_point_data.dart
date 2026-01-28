import '../system_curve.dart';
import '../working_point.dart';
import 'fan.dart';

/// {@template working_point_data.class}
/// Данные для графика рабочей точки.
/// 
/// Содержит вентилятор, кривую системы и рабочую точку для построения графика.
/// {@endtemplate}
class WorkingPointData {
  /// Вентилятор
  final Fan fan;

  /// Кривая системы
  final SystemCurve? systemCurve;

  /// Рабочая точка (точка пересечения кривых)
  final WorkingPoint? workingPoint;

  /// {@macro working_point_data.class}
  const WorkingPointData({
    required this.fan,
    this.systemCurve,
    this.workingPoint,
  });

  /// Создать данные из требований (для обратной совместимости)
  /// 
  /// Используется, когда кривая системы ещё не построена.
  factory WorkingPointData.fromRequirements({
    required Fan fan,
    required double requiredFlow,
    required double requiredPressure,
  }) {
    return WorkingPointData(
      fan: fan,
      systemCurve: null,
      workingPoint: null,
    );
  }
}

