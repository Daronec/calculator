import 'dart:typed_data';
import 'package:calc/core/hvac/report/hvac_report_data.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/export/pdf/charts_to_image.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/export/pdf/working_point_painter_for_pdf.dart';
import 'package:calc/core/hvac/equipment/working_point_data.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// {@template hvac_pdf_exporter.class}
/// Экспортёр HVAC отчёта в PDF.
/// 
/// PDF не знает про UI и не считает.
/// PDF получает готовый DTO и просто рендерит его.
/// {@endtemplate}
class HVACPdfExporter {
  /// Экспортировать отчёт в PDF
  /// 
  /// [data] — данные отчёта
  /// [l10n] — локализация (опциональная)
  /// 
  /// Возвращает PDF документ в виде Uint8List.
  static Future<Uint8List> export(
    HVACReportData data, [
    AppLocalizations? l10n,
  ]) async {
    final pdf = pw.Document();

    // Создаём график для PDF
    final chartData = WorkingPointData(
      fan: data.selectedFan,
      systemCurve: data.systemCurve,
      workingPoint: data.workingPoint,
    );

    final chartImage = await _chartToImage(chartData, l10n);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _title(data, l10n),
          pw.SizedBox(height: 20),
          _inputs(data, l10n),
          pw.SizedBox(height: 20),
          _results(data, l10n),
          pw.SizedBox(height: 20),
          pw.Image(pw.MemoryImage(chartImage)),
          pw.SizedBox(height: 20),
          _fanTable(data, l10n),
        ],
      ),
    );

    return pdf.save();
  }

  /// Конвертировать график в изображение
  static Future<Uint8List> _chartToImage(
    WorkingPointData chartData,
    AppLocalizations? l10n,
  ) async {
    final painter = WorkingPointPainterForPdf(chartData, l10n);
    
    return ChartsToImage.painterToPng(
      painter: painter,
      width: 600,
      height: 400,
    );
  }

  /// Титульный лист
  static pw.Widget _title(HVACReportData data, AppLocalizations? l10n) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          l10n?.hvacReportTitle ?? 'Отчёт по расчёту вентиляции',
          style: pw.TextStyle(
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text('${l10n?.projectLabel ?? 'Проект'}: ${data.projectName}'),
        pw.Text('${l10n?.dateLabel ?? 'Дата'}: ${_formatDate(data.date)}'),
        pw.Text('${l10n?.versionLabel ?? 'Версия'}: 1.0'),
      ],
    );
  }

  /// Исходные данные
  static pw.Widget _inputs(HVACReportData data, AppLocalizations? l10n) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          l10n?.inputDataTitle ?? 'Исходные данные',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            _tableRow(
              l10n?.airFlowLabelSimple ?? 'Расход воздуха',
              l10n != null
                  ? l10n.airFlowValue(data.airFlow.toStringAsFixed(2))
                  : '${data.airFlow.toStringAsFixed(2)} м³/с',
            ),
            _tableRow(
              l10n?.totalPressureLossLabel ?? 'Суммарные потери давления',
              l10n != null
                  ? l10n.pressureValue(data.pressureLoss.toStringAsFixed(0))
                  : '${data.pressureLoss.toStringAsFixed(0)} Па',
            ),
            _tableRow(
              l10n?.systemCoefficientLabel ?? 'Коэффициент системы (K)',
              l10n != null
                  ? l10n.systemCurveCoefficient(data.systemCurve.k.toStringAsFixed(2))
                  : '${data.systemCurve.k.toStringAsFixed(2)} Па/(м³/с)²',
            ),
          ],
        ),
      ],
    );
  }

  /// Результаты расчёта
  static pw.Widget _results(HVACReportData data, AppLocalizations? l10n) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          l10n?.calculationResultsTitle ?? 'Результаты расчёта',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            _tableRow(
              l10n?.workingPointFlowLabel ?? 'Рабочая точка (расход)',
              l10n != null
                  ? l10n.airFlowValue(data.workingPoint.flow.toStringAsFixed(2))
                  : '${data.workingPoint.flow.toStringAsFixed(2)} м³/с',
            ),
            _tableRow(
              l10n?.workingPointPressureLabel ?? 'Рабочая точка (давление)',
              l10n != null
                  ? l10n.pressureValue(data.workingPoint.pressure.toStringAsFixed(0))
                  : '${data.workingPoint.pressure.toStringAsFixed(0)} Па',
            ),
            _tableRow(
              l10n?.requiredPowerLabel ?? 'Требуемая мощность',
              l10n != null
                  ? l10n.powerValue(data.power.toStringAsFixed(2))
                  : '${data.power.toStringAsFixed(2)} кВт',
            ),
          ],
        ),
      ],
    );
  }

  /// Таблица сравнения вентиляторов
  static pw.Widget _fanTable(HVACReportData data, AppLocalizations? l10n) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          l10n?.equipmentSelectionTitle ?? 'Подбор оборудования',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          '${l10n?.selectedFanLabel ?? 'Выбранный вентилятор'}: ${data.selectedFan.manufacturer} ${data.selectedFan.model}',
        ),
        pw.SizedBox(height: 12),
        if (data.comparison.isNotEmpty) ...[
          pw.Text(
            l10n?.fanComparisonTitle ?? 'Сравнение вентиляторов',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(1),
              3: const pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                children: [
                  _tableCell(l10n?.fanLabel ?? 'Вентилятор', isHeader: true),
                  _tableCell(l10n?.pressureColumnLabel ?? 'Давление, Па', isHeader: true),
                  _tableCell(l10n?.powerColumnLabel ?? 'Мощность, кВт', isHeader: true),
                  _tableCell(l10n?.statusColumnLabel ?? 'Статус', isHeader: true),
                ],
              ),
              ...data.comparison.map((item) {
                return pw.TableRow(
                  children: [
                    _tableCell('${item.fan.manufacturer} ${item.fan.model}'),
                    _tableCell(item.workingPressure.toStringAsFixed(0)),
                    _tableCell(item.power.toStringAsFixed(2)),
                    _tableCell(
                      item.fits
                          ? (l10n?.suitable ?? 'Подходит')
                          : (l10n?.notSuitable ?? 'Не подходит'),
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ],
    );
  }

  /// Вспомогательная функция для создания строки таблицы
  static pw.TableRow _tableRow(String label, String value) {
    return pw.TableRow(
      children: [
        _tableCell(label),
        _tableCell(value),
      ],
    );
  }

  /// Вспомогательная функция для создания ячейки таблицы
  static pw.Widget _tableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: isHeader
            ? pw.TextStyle(fontWeight: pw.FontWeight.bold)
            : null,
      ),
    );
  }

  /// Форматирование даты
  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }
}

