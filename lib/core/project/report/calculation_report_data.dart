import 'dart:typed_data';

/// {@template calculation_report_data.class}
/// Данные одного расчёта для отчёта.
/// 
/// Содержит отформатированные данные для PDF.
/// Все значения уже в читаемом виде (с единицами измерения).
/// {@endtemplate}
class CalculationReportData {
  /// Название калькулятора
  final String calculatorTitle;

  /// Дата создания
  final DateTime createdAt;

  /// Входные данные (отформатированные)
  /// 
  /// Ключ: метка поля
  /// Значение: отформатированное значение с единицей (например, "0.8 m³/s")
  final Map<String, String> inputs;

  /// Результаты (отформатированные)
  /// 
  /// Ключ: метка результата
  /// Значение: отформатированное значение с единицей (например, "1.2 kW")
  final Map<String, String> results;

  /// Изображение графика (опционально)
  final Uint8List? chartImage;

  /// {@macro calculation_report_data.class}
  const CalculationReportData({
    required this.calculatorTitle,
    required this.createdAt,
    required this.inputs,
    required this.results,
    this.chartImage,
  });
}

