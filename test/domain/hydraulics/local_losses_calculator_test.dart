import 'package:test/test.dart';

import 'package:calc/features/calculator/domain/hydraulics/local_loss.dart';
import 'package:calc/features/calculator/domain/hydraulics/local_losses_calculator.dart';

/// Unit-тесты для LocalLossesCalculator
/// 
/// Проверяют корректность расчёта местных потерь давления.
void main() {
  group('LocalLossesCalculator', () {
    group('sumK', () {
      test('Local losses sum correctly', () {
        final losses = [
          LocalLoss(name: '90° elbow', k: 0.3),
          LocalLoss(name: 'ball valve', k: 0.1),
        ];

        expect(
          LocalLossesCalculator.sumK(losses),
          closeTo(0.4, 1e-9),
        );
      });

      test('Empty list returns zero', () {
        expect(
          LocalLossesCalculator.sumK([]),
          0.0,
        );
      });

      test('Single loss returns its k value', () {
        final losses = [
          LocalLoss(name: 'elbow', k: 0.25),
        ];

        expect(
          LocalLossesCalculator.sumK(losses),
          closeTo(0.25, 1e-9),
        );
      });

      test('Multiple losses sum correctly', () {
        final losses = [
          LocalLoss(name: 'elbow 1', k: 0.3),
          LocalLoss(name: 'elbow 2', k: 0.3),
          LocalLoss(name: 'valve', k: 0.05),
          LocalLoss(name: 'tee', k: 0.6),
        ];

        expect(
          LocalLossesCalculator.sumK(losses),
          closeTo(1.25, 1e-9),
        );
      });
    });

    group('calculateLocalLosses', () {
      test('Local losses calculation', () {
        // Формула: ΔP_local = ΣK * (ρ * v² / 2)
        // Для kSum = 0.3, ρ = 1000 кг/м³, v = 1 м/с
        // ΔP_local = 0.3 * (1000 * 1² / 2) = 0.3 * 500 = 150 Па
        final localLoss = LocalLossesCalculator.calculateLocalLosses(
          kSum: 0.3,
          density_kgm3: 1000.0,
          velocity_ms: 1.0,
        );

        expect(localLoss, closeTo(150.0, 1e-6));
      });

      test('Local losses with zero kSum returns zero', () {
        final localLoss = LocalLossesCalculator.calculateLocalLosses(
          kSum: 0.0,
          density_kgm3: 1000.0,
          velocity_ms: 1.0,
        );

        expect(localLoss, 0.0);
      });

      test('Local losses with high velocity', () {
        // Для kSum = 0.5, ρ = 1000 кг/м³, v = 5 м/с
        // ΔP_local = 0.5 * (1000 * 5² / 2) = 0.5 * 12500 = 6250 Па
        final localLoss = LocalLossesCalculator.calculateLocalLosses(
          kSum: 0.5,
          density_kgm3: 1000.0,
          velocity_ms: 5.0,
        );

        expect(localLoss, closeTo(6250.0, 1e-6));
      });

      test('Local losses with different density', () {
        // Для kSum = 0.2, ρ = 800 кг/м³ (масло), v = 2 м/с
        // ΔP_local = 0.2 * (800 * 2² / 2) = 0.2 * 1600 = 320 Па
        final localLoss = LocalLossesCalculator.calculateLocalLosses(
          kSum: 0.2,
          density_kgm3: 800.0,
          velocity_ms: 2.0,
        );

        expect(localLoss, closeTo(320.0, 1e-6));
      });
    });
  });
}
