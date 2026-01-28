import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';
import 'package:calc/features/calculator/domain/services/special_functions_service.dart';
import 'dart:math' as math;

void main() {
  group('PipeBendService Tests', () {
    late PipeBendService service;

    setUp(() {
      service = PipeBendService(
        specialFunctions: SpecialFunctionsService(),
      );
    });

    group('RUN/OFST/TRAV расчеты', () {
      test('calculateTravelFromRunOffset - базовый расчет', () {
        // RUN = 3, OFST = 4, TRAV = 5 (классический треугольник 3-4-5)
        final result = service.calculateTravelFromRunOffset(
          run: 3.0,
          offset: 4.0,
        );
        expect(result, closeTo(5.0, 0.001));
      });

      test('calculateTravelFromRunOffset - нулевые значения', () {
        expect(
          () => service.calculateTravelFromRunOffset(run: -1.0, offset: 4.0),
          throwsException,
        );
        expect(
          () => service.calculateTravelFromRunOffset(run: 3.0, offset: -1.0),
          throwsException,
        );
      });

      test('calculateAngleFromRunOffset - базовый расчет', () {
        // RUN = 3, OFST = 4, угол ≈ 53.13°
        final result = service.calculateAngleFromRunOffset(
          run: 3.0,
          offset: 4.0,
        );
        expect(result, closeTo(53.1301, 0.1));
      });

      test('calculateAngleFromRunOffset - RUN = 0', () {
        expect(
          () => service.calculateAngleFromRunOffset(run: 0.0, offset: 4.0),
          throwsException,
        );
      });

      test('calculateRunFromTravelOffset - базовый расчет', () {
        // TRAV = 5, OFST = 4, RUN = 3
        final result = service.calculateRunFromTravelOffset(
          travel: 5.0,
          offset: 4.0,
        );
        expect(result, closeTo(3.0, 0.001));
      });

      test('calculateRunFromTravelOffset - OFST >= TRAV', () {
        expect(
          () => service.calculateRunFromTravelOffset(travel: 4.0, offset: 4.0),
          throwsException,
        );
        expect(
          () => service.calculateRunFromTravelOffset(travel: 3.0, offset: 4.0),
          throwsException,
        );
      });

      test('calculateOffsetFromTravelRun - базовый расчет', () {
        // TRAV = 5, RUN = 3, OFST = 4
        final result = service.calculateOffsetFromTravelRun(
          travel: 5.0,
          run: 3.0,
        );
        expect(result, closeTo(4.0, 0.001));
      });

      test('calculateTravelFromOffsetAngle - базовый расчет', () {
        // OFST = 4, угол = 53.13°, TRAV ≈ 5
        final result = service.calculateTravelFromOffsetAngle(
          offset: 4.0,
          angleDegrees: 53.1301,
        );
        expect(result, closeTo(5.0, 0.01));
      });

      test('calculateAngleFromOffsetTravel - базовый расчет', () {
        // OFST = 4, TRAV = 5, угол ≈ 53.13°
        final result = service.calculateAngleFromOffsetTravel(
          offset: 4.0,
          travel: 5.0,
        );
        expect(result, closeTo(53.1301, 0.1));
      });

      test('calculateRunFromOffsetAngle - базовый расчет', () {
        // OFST = 4, угол = 53.13°, RUN ≈ 3
        final result = service.calculateRunFromOffsetAngle(
          offset: 4.0,
          angleDegrees: 53.1301,
        );
        expect(result, closeTo(3.0, 0.01));
      });

      test('calculateOffsetFromRunAngle - базовый расчет', () {
        // RUN = 3, угол = 53.13°, OFST ≈ 4
        final result = service.calculateOffsetFromRunAngle(
          run: 3.0,
          angleDegrees: 53.1301,
        );
        expect(result, closeTo(4.0, 0.01));
      });
    });

    group('CUT расчеты', () {
      test('calculateCut - базовый расчет', () {
        // TRAV = 10, TO = 2, GAP = 1, CUT = 7
        final result = service.calculateCut(
          travel: 10.0,
          takeOut: 2.0,
          gap: 1.0,
        );
        expect(result, closeTo(7.0, 0.001));
      });

      test('calculateCut - отрицательный результат', () {
        expect(
          () => service.calculateCut(
            travel: 2.0,
            takeOut: 1.0,
            gap: 2.0,
          ),
          throwsException,
        );
      });

      test('calculateCut - нулевые значения', () {
        final result = service.calculateCut(
          travel: 10.0,
          takeOut: 0.0,
          gap: 0.0,
        );
        expect(result, closeTo(10.0, 0.001));
      });
    });

    group('Дуги (IARC/CARC/OARC)', () {
      test('calculateArcLength - 90 градусов', () {
        // Радиус = 2, угол = 90°, длина дуги = π
        final result = service.calculateArcLength(
          radius: 2.0,
          angleDegrees: 90.0,
        );
        expect(result, closeTo(math.pi, 0.001));
      });

      test('calculateArcLength - 180 градусов', () {
        // Радиус = 1, угол = 180°, длина дуги = π
        final result = service.calculateArcLength(
          radius: 1.0,
          angleDegrees: 180.0,
        );
        expect(result, closeTo(math.pi, 0.001));
      });

      test('calculateArcLength - 360 градусов (полная окружность)', () {
        // Радиус = 1, угол = 360°, длина дуги = 2π
        final result = service.calculateArcLength(
          radius: 1.0,
          angleDegrees: 360.0,
        );
        expect(result, closeTo(2 * math.pi, 0.001));
      });

      test('calculateInnerArc - базовый расчет', () {
        final result = service.calculateInnerArc(
          innerRadius: 2.0,
          angleDegrees: 90.0,
        );
        expect(result, closeTo(math.pi, 0.001));
      });

      test('calculateCenterArc - базовый расчет', () {
        final result = service.calculateCenterArc(
          centerRadius: 2.5,
          angleDegrees: 90.0,
        );
        expect(result, closeTo(2.5 * math.pi / 2, 0.001));
      });

      test('calculateOuterArc - базовый расчет', () {
        final result = service.calculateOuterArc(
          outerRadius: 3.0,
          angleDegrees: 90.0,
        );
        expect(result, closeTo(3.0 * math.pi / 2, 0.001));
      });
    });

    group('FIT° расчеты', () {
      test('calculateFitAngle - базовый расчет', () {
        // RUN = 3, OFST = 4, FIT° ≈ 53.13°
        final result = service.calculateFitAngle(
          offset: 4.0,
          run: 3.0,
        );
        expect(result, closeTo(53.1301, 0.1));
      });

      test('calculateFitAngle - RUN = 0', () {
        expect(
          () => service.calculateFitAngle(offset: 4.0, run: 0.0),
          throwsException,
        );
      });
    });

    group('BEND расчеты', () {
      test('calculateLengthForOffsetBend - базовый расчет без advance', () {
        // RUN = 3, OFST = 4, LNTH = 5
        final result = service.calculateLengthForOffsetBend(
          offset: 4.0,
          run: 3.0,
        );
        expect(result, closeTo(5.0, 0.001));
      });

      test('calculateLengthForOffsetBend - с advance', () {
        // RUN = 5, OFST = 4, advance = 2, effectiveRun = 3, LNTH = 5
        final result = service.calculateLengthForOffsetBend(
          offset: 4.0,
          run: 5.0,
          advance: 2.0,
        );
        expect(result, closeTo(5.0, 0.001));
      });

      test('calculateLengthForOffsetBend - отрицательный advance', () {
        expect(
          () => service.calculateLengthForOffsetBend(
            offset: 4.0,
            run: 3.0,
            advance: -1.0,
          ),
          throwsException,
        );
      });
    });
  });
}

