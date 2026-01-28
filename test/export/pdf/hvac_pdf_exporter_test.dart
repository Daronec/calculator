import 'dart:typed_data';
import 'package:calc/core/hvac/equipment/fan.dart';
import 'package:calc/core/hvac/equipment/fan_curve.dart';
import 'package:calc/core/hvac/report/fan_comparison_item.dart';
import 'package:calc/core/hvac/report/hvac_report_data.dart';
import 'package:calc/core/hvac/system_curve.dart';
import 'package:calc/core/hvac/working_point.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/export/pdf/hvac_pdf_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HVACPdfExporter', () {
    test('generates PDF bytes', () async {
      final fakeFan = Fan(
        id: 'fan1',
        manufacturer: 'Test',
        model: 'T100',
        pressureCurve: FanCurve([
          CurvePoint(0.5, 1200),
          CurvePoint(1.0, 800),
        ]),
        powerCurve: FanCurve([
          CurvePoint(0.5, 0.8),
          CurvePoint(1.0, 1.2),
        ]),
        maxEfficiency: 0.7,
      );

      final data = HVACReportData(
        projectName: 'Test Project',
        date: DateTime.now(),
        airFlow: 0.8,
        pressureLoss: 700,
        systemCurve: SystemCurve(k: 1000),
        selectedFan: fakeFan,
        workingPoint: WorkingPoint(0.8, 700),
        power: 1.2,
        comparison: [
          FanComparisonItem(
            fan: fakeFan,
            workingPressure: 720,
            power: 1.2,
            fits: true,
          ),
        ],
      );

      final bytes = await HVACPdfExporter.export(data);

      expect(bytes, isA<Uint8List>());
      expect(bytes.isNotEmpty, true);
      expect(bytes.length, greaterThan(1000)); // PDF должен быть достаточно большим
    });
  });
}

