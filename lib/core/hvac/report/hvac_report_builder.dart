import '../equipment/fan.dart';
import '../system_curve.dart';
import '../working_point_solver.dart';
import 'fan_comparison_item.dart';
import 'hvac_report_data.dart';

/// {@template hvac_report_builder.class}
/// Сборщик данных для HVAC отчёта.
/// 
/// Собирает все необходимые данные для формирования отчёта.
/// PDF не знает, как получены данные - он просто их рендерит.
/// {@endtemplate}
class HVACReportBuilder {
  /// Построить данные отчёта
  /// 
  /// [projectName] — название проекта
  /// [airFlow] — расход воздуха (м³/с)
  /// [pressureLoss] — суммарные потери давления (Па)
  /// [systemCurve] — кривая системы
  /// [selectedFan] — выбранный вентилятор
  /// [comparison] — список вентиляторов для сравнения
  static HVACReportData build({
    required String projectName,
    required double airFlow,
    required double pressureLoss,
    required SystemCurve systemCurve,
    required Fan selectedFan,
    required List<FanComparisonItem> comparison,
  }) {
    // Находим рабочую точку
    final workingPoint = WorkingPointSolver.solve(
      fanCurve: selectedFan.pressureCurve,
      systemCurve: systemCurve,
    );

    if (workingPoint == null) {
      throw StateError(
        'Не удалось найти рабочую точку для выбранного вентилятора',
      );
    }

    // Получаем мощность при рабочей точке
    final power = selectedFan.powerCurve.valueAt(workingPoint.flow);

    return HVACReportData(
      projectName: projectName,
      date: DateTime.now(),
      airFlow: airFlow,
      pressureLoss: pressureLoss,
      systemCurve: systemCurve,
      selectedFan: selectedFan,
      workingPoint: workingPoint,
      power: power,
      comparison: comparison,
    );
  }
}

