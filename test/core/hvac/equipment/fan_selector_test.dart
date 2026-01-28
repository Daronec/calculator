import 'package:calc/core/hvac/equipment/fan.dart';
import 'package:calc/core/hvac/equipment/fan_catalog.dart';
import 'package:calc/core/hvac/equipment/fan_curve.dart';
import 'package:calc/core/hvac/equipment/fan_selection_request.dart';
import 'package:calc/core/hvac/equipment/fan_selector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FanSelector', () {
    test('selects fan that fits requirements', () {
      final fan = Fan(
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

      final results = FanSelector.select(
        FanCatalog([fan]),
        FanSelectionRequest(
          requiredFlow: 0.8,
          requiredPressure: 700,
        ),
      );

      expect(results.length, 1);
      expect(results.first.fits, true);
      expect(results.first.workingPressure, greaterThan(700));
    });

    test('marks fan as not fitting when pressure insufficient', () {
      final fan = Fan(
        id: 'fan1',
        manufacturer: 'Test',
        model: 'T100',
        pressureCurve: FanCurve([
          CurvePoint(0.5, 500),
          CurvePoint(1.0, 300),
        ]),
        powerCurve: FanCurve([
          CurvePoint(0.5, 0.5),
          CurvePoint(1.0, 0.8),
        ]),
        maxEfficiency: 0.6,
      );

      final results = FanSelector.select(
        FanCatalog([fan]),
        FanSelectionRequest(
          requiredFlow: 0.8,
          requiredPressure: 700,
        ),
      );

      expect(results.length, 1);
      expect(results.first.fits, false);
      expect(results.first.workingPressure, lessThan(700));
    });

    test('handles multiple fans', () {
      final fan1 = Fan(
        id: 'fan1',
        manufacturer: 'Test',
        model: 'T100',
        pressureCurve: FanCurve([CurvePoint(0.5, 1200), CurvePoint(1.0, 800)]),
        powerCurve: FanCurve([CurvePoint(0.5, 0.8), CurvePoint(1.0, 1.2)]),
        maxEfficiency: 0.7,
      );

      final fan2 = Fan(
        id: 'fan2',
        manufacturer: 'Test',
        model: 'T200',
        pressureCurve: FanCurve([CurvePoint(0.5, 500), CurvePoint(1.0, 300)]),
        powerCurve: FanCurve([CurvePoint(0.5, 0.5), CurvePoint(1.0, 0.8)]),
        maxEfficiency: 0.6,
      );

      final results = FanSelector.select(
        FanCatalog([fan1, fan2]),
        FanSelectionRequest(
          requiredFlow: 0.8,
          requiredPressure: 700,
        ),
      );

      expect(results.length, 2);
      expect(results.firstWhere((r) => r.fan.id == 'fan1').fits, true);
      expect(results.firstWhere((r) => r.fan.id == 'fan2').fits, false);
    });
  });
}

