import '../system_type.dart';
import 'calculation_report_data.dart';

/// {@template system_report_data.class}
/// Данные одной инженерной системы для отчёта.
/// {@endtemplate}
class SystemReportData {
  /// Название системы
  final String systemName;

  /// Тип системы
  final SystemType type;

  /// Список расчётов в системе
  final List<CalculationReportData> calculations;

  /// {@macro system_report_data.class}
  const SystemReportData({
    required this.systemName,
    required this.type,
    required this.calculations,
  });
}

