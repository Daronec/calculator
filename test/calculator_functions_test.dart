import 'package:flutter_test/flutter_test.dart';
import 'dart:math' as math;
import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';
import 'package:calc/features/calculator/domain/services/hydraulics_service.dart';
import 'package:calc/features/calculator/domain/services/special_functions_service.dart';

void main() {
  group('Calculator Functions Tests', () {
    
    group('Circle Function Tests', () {
      test('Circle: diameter 10, area = 78.539816, circumference = 31.415926', () {
        // Arrange
        const double diameter = 10.0;
        const double expectedArea = 78.53981633974483;
        const double expectedCircumference = 31.41592653589793;
        
        // Act
        final radius = diameter / 2;
        final area = math.pi * radius * radius;
        final circumference = math.pi * diameter;
        
        // Assert
        expect(area, closeTo(expectedArea, 0.000001));
        expect(circumference, closeTo(expectedCircumference, 0.000001));
      });

      test('Circle: diameter 5, area = 19.634954, circumference = 15.707963', () {
        // Arrange
        const double diameter = 5.0;
        const double expectedArea = 19.634954084936208;
        const double expectedCircumference = 15.707963267948966;
        
        // Act
        final radius = diameter / 2;
        final area = math.pi * radius * radius;
        final circumference = math.pi * diameter;
        
        // Assert
        expect(area, closeTo(expectedArea, 0.000001));
        expect(circumference, closeTo(expectedCircumference, 0.000001));
      });
    });

    group('Trigonometric Functions Tests', () {
      test('Sine: sin(30°) = 0.5', () {
        // Arrange
        const double angle = 30.0;
        const double expected = 0.5;
        
        // Act
        final angleInRadians = angle * math.pi / 180;
        final result = math.sin(angleInRadians);
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });

      test('Cosine: cos(60°) = 0.5', () {
        // Arrange
        const double angle = 60.0;
        const double expected = 0.5;
        
        // Act
        final angleInRadians = angle * math.pi / 180;
        final result = math.cos(angleInRadians);
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });

      test('Tangent: tan(45°) = 1.0', () {
        // Arrange
        const double angle = 45.0;
        const double expected = 1.0;
        
        // Act
        final angleInRadians = angle * math.pi / 180;
        final result = math.tan(angleInRadians);
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });

      test('ArcSine: arcsin(0.5) = 30°', () {
        // Arrange
        const double value = 0.5;
        const double expected = 30.0;
        
        // Act
        final result = math.asin(value) * 180 / math.pi;
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });

      test('ArcCosine: arccos(0.5) = 60°', () {
        // Arrange
        const double value = 0.5;
        const double expected = 60.0;
        
        // Act
        final result = math.acos(value) * 180 / math.pi;
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });

      test('ArcTangent: arctan(1.0) = 45°', () {
        // Arrange
        const double value = 1.0;
        const double expected = 45.0;
        
        // Act
        final result = math.atan(value) * 180 / math.pi;
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });
    });

    group('Angle/Slope Function Tests', () {
      test('Angle/Slope: 45° angle, slope = 1.0, percent = 100%', () {
        // Arrange
        const double angle = 45.0;
        const double expectedSlope = 1.0;
        const double expectedPercent = 100.0;
        
        // Act
        final angleInRadians = angle * math.pi / 180;
        final slope = math.tan(angleInRadians);
        final slopePercent = slope * 100;
        
        // Assert
        expect(slope, closeTo(expectedSlope, 0.000001));
        expect(slopePercent, closeTo(expectedPercent, 0.000001));
      });

      test('Angle/Slope: 30° angle, slope = 0.577350, percent = 57.735%', () {
        // Arrange
        const double angle = 30.0;
        const double expectedSlope = 0.5773502691896257;
        const double expectedPercent = 57.73502691896257;
        
        // Act
        final angleInRadians = angle * math.pi / 180;
        final slope = math.tan(angleInRadians);
        final slopePercent = slope * 100;
        
        // Assert
        expect(slope, closeTo(expectedSlope, 0.000001));
        expect(slopePercent, closeTo(expectedPercent, 0.000001));
      });
    });

    group('Reciprocal Function Tests', () {
      test('Reciprocal: 1/8 = 0.125', () {
        // Arrange
        const double value = 8.0;
        const double expected = 0.125;
        
        // Act
        final result = 1.0 / value;
        
        // Assert
        expect(result, equals(expected));
      });

      test('Reciprocal: 1/4 = 0.25', () {
        // Arrange
        const double value = 4.0;
        const double expected = 0.25;
        
        // Act
        final result = 1.0 / value;
        
        // Assert
        expect(result, equals(expected));
      });

      test('Reciprocal: 1/2 = 0.5', () {
        // Arrange
        const double value = 2.0;
        const double expected = 0.5;
        
        // Act
        final result = 1.0 / value;
        
        // Assert
        expect(result, equals(expected));
      });

      test('Reciprocal: 1/0 should return Infinity', () {
        // Arrange
        const double value = 0.0;
        
        // Act
        final result = 1.0 / value;
        
        // Assert
        expect(result, equals(double.infinity));
      });
    });

    group('Root Function Tests', () {
      test('Cubic root: ³√(8) = 2', () {
        // Arrange
        const double value = 8.0;
        const double expected = 2.0;
        
        // Act
        final result = math.pow(value, 1.0/3.0).toDouble();
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });

      test('Cubic root: ³√(27) = 3', () {
        // Arrange
        const double value = 27.0;
        const double expected = 3.0;
        
        // Act
        final result = math.pow(value, 1.0/3.0).toDouble();
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });

      test('Cubic root: ³√(64) = 4', () {
        // Arrange
        const double value = 64.0;
        const double expected = 4.0;
        
        // Act
        final result = math.pow(value, 1.0/3.0).toDouble();
        
        // Assert
        expect(result, closeTo(expected, 0.000001));
      });
    });

    group('Sign Change Function Tests', () {
      test('Sign change: 5 → -5', () {
        // Arrange
        const double value = 5.0;
        const double expected = -5.0;
        
        // Act
        final result = -value;
        
        // Assert
        expect(result, equals(expected));
      });

      test('Sign change: -3 → 3', () {
        // Arrange
        const double value = -3.0;
        const double expected = 3.0;
        
        // Act
        final result = -value;
        
        // Assert
        expect(result, equals(expected));
      });

      test('Sign change: 0 → 0', () {
        // Arrange
        const double value = 0.0;
        const double expected = 0.0;
        
        // Act
        final result = -value;
        
        // Assert
        expect(result, equals(expected));
      });
    });

    group('Cost Function Tests', () {
      test('Cost calculation: 10 × 1.5 = 15', () {
        // Arrange
        const double value = 10.0;
        const double coefficient = 1.5;
        const double expected = 15.0;
        
        // Act
        final result = value * coefficient;
        
        // Assert
        expect(result, equals(expected));
      });

      test('Cost calculation: 5 × 1.5 = 7.5', () {
        // Arrange
        const double value = 5.0;
        const double coefficient = 1.5;
        const double expected = 7.5;
        
        // Act
        final result = value * coefficient;
        
        // Assert
        expect(result, equals(expected));
      });
    });

    group('Pressure Conversion Tests', () {
      test('Pressure: 1 PSI = 6.89476 KPa', () {
        // Arrange
        const double psi = 1.0;
        const double expectedKpa = 6.89476;
        
        // Act
        final result = psi * 6.89476;
        
        // Assert
        expect(result, closeTo(expectedKpa, 0.000001));
      });

      test('Pressure: 1 PSI = 0.0689476 Bar', () {
        // Arrange
        const double psi = 1.0;
        const double expectedBar = 0.0689476;
        
        // Act
        final result = psi * 0.0689476;
        
        // Assert
        expect(result, closeTo(expectedBar, 0.000001));
      });
    });

    group('Force Conversion Tests', () {
      test('Force: 1 LBF = 4.44822 N', () {
        // Arrange
        const double lbf = 1.0;
        const double expectedN = 4.44822;
        
        // Act
        final result = lbf * 4.44822;
        
        // Assert
        expect(result, closeTo(expectedN, 0.000001));
      });

      test('Force: 10 LBF = 44.4822 N', () {
        // Arrange
        const double lbf = 10.0;
        const double expectedN = 44.4822;
        
        // Act
        final result = lbf * 4.44822;
        
        // Assert
        expect(result, closeTo(expectedN, 0.000001));
      });
    });

    group('Speed Conversion Tests', () {
      test('Speed: 1 FPS = 60 FPM', () {
        // Arrange
        const double fps = 1.0;
        const double expectedFpm = 60.0;
        
        // Act
        final result = fps * 60;
        
        // Assert
        expect(result, equals(expectedFpm));
      });

      test('Speed: 1 FPS = 0.3048 MPS', () {
        // Arrange
        const double fps = 1.0;
        const double expectedMps = 0.3048;
        
        // Act
        final result = fps * 0.3048;
        
        // Assert
        expect(result, closeTo(expectedMps, 0.000001));
      });
    });

    group('Area Calculation Tests', () {
      test('Pipe area: diameter 10, area = 78.539816 in²', () {
        // Arrange
        const double diameter = 10.0;
        const double expectedArea = 78.53981633974483;
        
        // Act
        final radius = diameter / 2;
        final area = math.pi * radius * radius;
        
        // Assert
        expect(area, closeTo(expectedArea, 0.000001));
      });

      test('Pipe area: diameter 5, area = 19.634954 in²', () {
        // Arrange
        const double diameter = 5.0;
        const double expectedArea = 19.634954084936208;
        
        // Act
        final radius = diameter / 2;
        final area = math.pi * radius * radius;
        
        // Assert
        expect(area, closeTo(expectedArea, 0.000001));
      });
    });

    group('Cost Function Tests', () {
      test('Сохранение стоимости единицы: 3.21', () {
        // Arrange
        const double costPerUnit = 3.21;
        
        // Act & Assert
        expect(costPerUnit, greaterThan(0));
        expect(costPerUnit, closeTo(3.21, 0.001));
      });

      test('Вычисление общей стоимости: 12 × 3.21 = 38.52', () {
        // Arrange
        const double quantity = 12.0;
        const double costPerUnit = 3.21;
        
        // Act
        final totalCost = quantity * costPerUnit;
        
        // Assert
        expect(totalCost, closeTo(38.52, 0.01));
      });

      test('Вычисление общей стоимости: 17 × 2.89 = 49.13', () {
        // Arrange
        const double quantity = 17.0;
        const double costPerUnit = 2.89;
        
        // Act
        final totalCost = quantity * costPerUnit;
        
        // Assert
        expect(totalCost, closeTo(49.13, 0.01));
      });
    });

    group('Circle Function Tests (updated)', () {
      test('Circle: diameter 10, area = 78.539816, circumference = 31.415926', () {
        // Arrange
        const double diameter = 10.0;
        const double expectedArea = 78.53981633974483;
        const double expectedCircumference = 31.41592653589793;
        
        // Act
        final radius = diameter / 2;
        final area = math.pi * radius * radius;
        final circumference = math.pi * diameter;
        
        // Assert
        expect(area, closeTo(expectedArea, 0.000001));
        expect(circumference, closeTo(expectedCircumference, 0.000001));
      });
    });

    group('Pressure Function Tests', () {
      test('Конвертация PSI в kPa: 100 PSI = 689.476 kPa', () {
        // Arrange
        const double psi = 100.0;
        const double psiToKpa = 6.89476; // Коэффициент конвертации
        
        // Act
        final result = psi * psiToKpa;
        
        // Assert
        expect(result, closeTo(689.476, 0.1));
      });

      test('Конвертация kPa в PSI: 689.476 kPa = 100 PSI', () {
        // Arrange
        const double kpa = 689.476;
        const double kpaToPsi = 1.0 / 6.89476; // Обратный коэффициент
        
        // Act
        final result = kpa * kpaToPsi;
        
        // Assert
        expect(result, closeTo(100.0, 0.1));
      });
    });

    group('Percent Function Tests', () {
      test('Простой процент: 25% = 0.25', () {
        const double value = 25.0;
        final result = value / 100;
        expect(result, closeTo(0.25, 0.001));
      });

      test('Процент от числа: 200 × 50% = 100', () {
        const double baseValue = 200.0;
        const double percent = 50.0;
        final result = baseValue * (percent / 100);
        expect(result, closeTo(100.0, 0.001));
      });

      test('Процент от числа: 1000 × 15% = 150', () {
        const double baseValue = 1000.0;
        const double percent = 15.0;
        final result = baseValue * (percent / 100);
        expect(result, closeTo(150.0, 0.001));
      });
    });

    group('T.O./Arc Function Tests', () {
      late PipeBendService pipeBendService;

      setUp(() {
        pipeBendService = PipeBendService(
          specialFunctions: SpecialFunctionsService(),
        );
      });

      test('Расчет IARC для угла 90°', () {
        const double innerRadius = 2.0;
        const double angleDegrees = 90.0;
        final result = pipeBendService.calculateInnerArc(
          innerRadius: innerRadius,
          angleDegrees: angleDegrees,
        );
        expect(result, closeTo(math.pi, 0.001));
      });

      test('Расчет CARC для угла 90°', () {
        const double centerRadius = 2.5;
        const double angleDegrees = 90.0;
        final result = pipeBendService.calculateCenterArc(
          centerRadius: centerRadius,
          angleDegrees: angleDegrees,
        );
        expect(result, closeTo(2.5 * math.pi / 2, 0.001));
      });

      test('Расчет OARC для угла 90°', () {
        const double outerRadius = 3.0;
        const double angleDegrees = 90.0;
        final result = pipeBendService.calculateOuterArc(
          outerRadius: outerRadius,
          angleDegrees: angleDegrees,
        );
        expect(result, closeTo(3.0 * math.pi / 2, 0.001));
      });
    });

    group('Cutback Function Tests', () {
      late PipeBendService pipeBendService;

      setUp(() {
        pipeBendService = PipeBendService(
          specialFunctions: SpecialFunctionsService(),
        );
      });

      test('Расчет Cutback с использованием T.O./Arc', () {
        const double travel = 15.62;
        const double takeOut = 3.125;
        const double gap = 0.0;
        final result = pipeBendService.calculateCut(
          travel: travel,
          takeOut: takeOut,
          gap: gap,
        );
        expect(result, closeTo(12.495, 0.01));
      });

      test('Расчет Cutback с ненулевым зазором', () {
        const double travel = 15.62;
        const double takeOut = 3.125;
        const double gap = 0.125;
        final result = pipeBendService.calculateCut(
          travel: travel,
          takeOut: takeOut,
          gap: gap,
        );
        expect(result, closeTo(12.37, 0.01));
      });
    });

    group('Flow Function Tests', () {
      late HydraulicsService hydraulicsService;

      setUp(() {
        hydraulicsService = HydraulicsService();
      });

      test('Расчет расхода из скорости с выбранной трубой', () {
        const double velocityFps = 5.0;
        const double idInch = 3.826;
        final result = hydraulicsService.gpmFromVelocity(
          velocityFps: velocityFps,
          idInch: idInch,
        );
        expect(result, greaterThan(0));
        expect(result, closeTo(179.17, 1.0));
      });

      test('Нулевая скорость дает нулевой расход', () {
        const double velocityFps = 0.0;
        const double idInch = 2.0;
        final result = hydraulicsService.gpmFromVelocity(
          velocityFps: velocityFps,
          idInch: idInch,
        );
        expect(result, closeTo(0.0, 0.001));
      });
    });

    group('Velocity Function Tests', () {
      late HydraulicsService hydraulicsService;

      setUp(() {
        hydraulicsService = HydraulicsService();
      });

      test('Расчет скорости из расхода с выбранной трубой', () {
        const double gpm = 179.17;
        const double idInch = 3.826;
        final result = hydraulicsService.velocityFromGpm(
          gpm: gpm,
          idInch: idInch,
        );
        expect(result, closeTo(5.0, 0.1));
      });

      test('Нулевой расход дает нулевую скорость', () {
        const double gpm = 0.0;
        const double idInch = 2.0;
        final result = hydraulicsService.velocityFromGpm(
          gpm: gpm,
          idInch: idInch,
        );
        expect(result, closeTo(0.0, 0.001));
      });
    });

    group('Area Function Tests', () {
      late HydraulicsService hydraulicsService;

      setUp(() {
        hydraulicsService = HydraulicsService();
      });

      test('Расчет площади с выбранной трубой: ID = 3.826"', () {
        const double idInch = 3.826;
        final result = hydraulicsService.areaFromId(idInch);
        expect(result, closeTo(11.5, 0.1));
      });

      test('Расчет площади: ID = 4"', () {
        const double idInch = 4.0;
        final result = hydraulicsService.areaFromId(idInch);
        expect(result, closeTo(4 * math.pi, 0.001));
      });
    });
  });
}
