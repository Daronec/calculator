import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/domain/services/hydraulics_service.dart';
import 'dart:math' as math;

void main() {
  group('HydraulicsService Tests', () {
    late HydraulicsService service;

    setUp(() {
      service = HydraulicsService();
    });

    group('Площадь сечения', () {
      test('areaFromId - базовый расчет', () {
        // ID = 2 дюйма, площадь = π * (1)² = π
        final result = service.areaFromId(2.0);
        expect(result, closeTo(math.pi, 0.001));
      });

      test('areaFromId - ID = 0', () {
        expect(
          () => service.areaFromId(0.0),
          throwsException,
        );
      });

      test('areaFromId - отрицательный ID', () {
        expect(
          () => service.areaFromId(-1.0),
          throwsException,
        );
      });
    });

    group('Расход и скорость', () {
      test('gpmFromVelocity - базовый расчет', () {
        // Скорость = 5 ft/s, ID = 2 дюйма
        // Площадь = π in² = π/144 ft²
        // Q = 5 * (π/144) * 448.831 ≈ 48.9 GPM
        final result = service.gpmFromVelocity(
          velocityFps: 5.0,
          idInch: 2.0,
        );
        expect(result, greaterThan(0));
        expect(result, closeTo(48.9, 1.0));
      });

      test('velocityFromGpm - обратный расчет', () {
        // Сначала вычисляем GPM из скорости
        final gpm = service.gpmFromVelocity(
          velocityFps: 5.0,
          idInch: 2.0,
        );
        
        // Затем вычисляем скорость обратно из GPM
        final velocity = service.velocityFromGpm(
          gpm: gpm,
          idInch: 2.0,
        );
        
        expect(velocity, closeTo(5.0, 0.01));
      });

      test('gpmFromVelocity - нулевая скорость', () {
        final result = service.gpmFromVelocity(
          velocityFps: 0.0,
          idInch: 2.0,
        );
        expect(result, closeTo(0.0, 0.001));
      });

      test('velocityFromGpm - нулевой расход', () {
        final result = service.velocityFromGpm(
          gpm: 0.0,
          idInch: 2.0,
        );
        expect(result, closeTo(0.0, 0.001));
      });
    });

    group('Число Рейнольдса', () {
      test('reynolds - базовый расчет', () {
        // Скорость = 5 ft/s = 1.524 m/s
        // ID = 2 дюйма = 0.0508 м
        // nu = 1e-6 m²/s (вода при 20°C)
        // Re = (1.524 * 0.0508) / 1e-6 ≈ 77,400
        final result = service.reynolds(
          velocityFps: 5.0,
          idInch: 2.0,
          kinematicViscosity: 1e-6,
        );
        expect(result, closeTo(77400, 100));
      });

      test('reynolds - нулевая вязкость', () {
        expect(
          () => service.reynolds(
            velocityFps: 5.0,
            idInch: 2.0,
            kinematicViscosity: 0.0,
          ),
          throwsException,
        );
      });
    });

    group('Коэффициент трения Swamee-Jain', () {
      test('swameeJain - базовый расчет', () {
        // Шероховатость = 0.0001 дюйма (гладкая труба)
        // ID = 2 дюйма
        // Re = 100000 (турбулентный поток)
        final result = service.swameeJain(
          roughnessInch: 0.0001,
          idInch: 2.0,
          reynoldsNumber: 100000.0,
        );
        
        // Коэффициент трения должен быть в диапазоне 0.01-0.1 для турбулентного потока
        expect(result, greaterThan(0.01));
        expect(result, lessThan(0.1));
      });

      test('swameeJain - высокое число Рейнольдса', () {
        final result = service.swameeJain(
          roughnessInch: 0.0001,
          idInch: 2.0,
          reynoldsNumber: 1000000.0,
        );
        expect(result, greaterThan(0));
        expect(result, lessThan(0.1));
      });

      test('swameeJain - нулевое число Рейнольдса', () {
        expect(
          () => service.swameeJain(
            roughnessInch: 0.0001,
            idInch: 2.0,
            reynoldsNumber: 0.0,
          ),
          throwsException,
        );
      });
    });

    group('Падение напора Darcy-Weisbach', () {
      test('darcyWeisbachHeadLoss - базовый расчет', () {
        // f = 0.02, L = 100 ft, V = 5 ft/s, ID = 2 дюйма
        final result = service.darcyWeisbachHeadLoss(
          frictionFactor: 0.02,
          lengthFt: 100.0,
          velocityFps: 5.0,
          idInch: 2.0,
        );
        
        // Падение напора должно быть положительным
        expect(result, greaterThan(0));
        expect(result, lessThan(100)); // Разумное значение для данных параметров
      });

      test('headLossPerFoot - базовый расчет', () {
        // f = 0.02, V = 5 ft/s, ID = 2 дюйма
        final result = service.headLossPerFoot(
          frictionFactor: 0.02,
          velocityFps: 5.0,
          idInch: 2.0,
        );
        
        expect(result, greaterThan(0));
        
        // Падение напора на фут должно быть меньше, чем на 100 футов
        final headLoss100ft = service.darcyWeisbachHeadLoss(
          frictionFactor: 0.02,
          lengthFt: 100.0,
          velocityFps: 5.0,
          idInch: 2.0,
        );
        expect(result * 100, closeTo(headLoss100ft, 0.01));
      });

      test('darcyWeisbachHeadLoss - нулевая длина', () {
        final result = service.darcyWeisbachHeadLoss(
          frictionFactor: 0.02,
          lengthFt: 0.0,
          velocityFps: 5.0,
          idInch: 2.0,
        );
        expect(result, closeTo(0.0, 0.001));
      });
    });
  });
}

