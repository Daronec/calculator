import '../calculation_entry.dart';
import '../project.dart';
import '../system.dart';
import 'calculation_report_data.dart';
import 'project_report_data.dart';
import 'system_report_data.dart';

/// {@template project_report_builder.class}
/// Сборщик данных для Project PDF отчёта.
/// 
/// Собирает все данные проекта в формат, готовый для PDF экспорта.
/// Builder ничего не считает - только трансформирует данные.
/// {@endtemplate}
class ProjectReportBuilder {
  /// Построить данные отчёта из проекта
  /// 
  /// [project] — проект для отчёта
  static ProjectReportData build(Project project) {
    return ProjectReportData(
      projectName: project.name,
      createdAt: project.createdAt,
      systems: project.systems.map(_buildSystem).toList(),
    );
  }

  /// Построить данные системы
  static SystemReportData _buildSystem(System system) {
    return SystemReportData(
      systemName: system.name,
      type: system.type,
      calculations: system.calculations.map(_buildCalculation).toList(),
    );
  }

  /// Построить данные расчёта
  /// 
  /// В реальной реализации здесь нужно будет форматировать значения
  /// с единицами измерения, используя Calculator и UnitsRegistry.
  static CalculationReportData _buildCalculation(CalculationEntry entry) {
    // Форматируем входные данные
    final inputs = entry.snapshot.inputBaseValues.map(
      (key, value) => MapEntry(key, value.toStringAsFixed(2)),
    );

    // Форматируем результаты
    final results = entry.snapshot.resultsBaseValues.map(
      (key, value) => MapEntry(key, value.toStringAsFixed(2)),
    );

    return CalculationReportData(
      calculatorTitle: entry.calculatorId,
      createdAt: entry.createdAt,
      inputs: inputs,
      results: results,
      chartImage: null, // TODO: Добавить генерацию графиков при необходимости
    );
  }
}

