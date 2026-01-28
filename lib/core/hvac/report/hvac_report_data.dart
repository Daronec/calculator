import '../equipment/fan.dart';
import '../system_curve.dart';
import '../working_point.dart';
import 'fan_comparison_item.dart';

/// {@template hvac_report_data.class}
/// Данные для HVAC отчёта.
/// 
/// Единый DTO, содержащий все данные для формирования PDF отчёта.
/// Формируется один раз после расчётов и используется в UI и PDF.
/// {@endtemplate}
class HVACReportData {
  /// Название проекта
  final String projectName;

  /// Дата расчёта
  final DateTime date;

  /// Расход воздуха (м³/с)
  final double airFlow;

  /// Суммарные потери давления (Па)
  final double pressureLoss;

  /// Кривая системы
  final SystemCurve systemCurve;

  /// Выбранный вентилятор
  final Fan selectedFan;

  /// Рабочая точка
  final WorkingPoint workingPoint;

  /// Требуемая мощность (кВт)
  final double power;

  /// Список вентиляторов для сравнения
  final List<FanComparisonItem> comparison;

  /// {@macro hvac_report_data.class}
  const HVACReportData({
    required this.projectName,
    required this.date,
    required this.airFlow,
    required this.pressureLoss,
    required this.systemCurve,
    required this.selectedFan,
    required this.workingPoint,
    required this.power,
    required this.comparison,
  });
}

