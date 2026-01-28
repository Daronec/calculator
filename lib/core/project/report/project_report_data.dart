import 'system_report_data.dart';

/// {@template project_report_data.class}
/// Данные всего проекта для отчёта.
/// 
/// Единый DTO, содержащий все данные для формирования Project PDF.
/// {@endtemplate}
class ProjectReportData {
  /// Название проекта
  final String projectName;

  /// Дата создания проекта
  final DateTime createdAt;

  /// Список инженерных систем
  final List<SystemReportData> systems;

  /// {@macro project_report_data.class}
  const ProjectReportData({
    required this.projectName,
    required this.createdAt,
    required this.systems,
  });
}

