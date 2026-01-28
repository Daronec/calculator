import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/draft_feet_inch.dart';
import 'package:calc/features/calculator/domain/calculation/input/draft_fraction.dart';
import 'package:calc/features/calculator/domain/calculation/formatting/number_formatter.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:calc/features/calculator/domain/calculation/core/unary_op.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TokenController - Fractions & Feet-Inch', () {
    late TokenController controller;

    setUp(() {
      controller = TokenController();
    });

    group('Fractions', () {
      test('3 1/2 + 1/4 = 3.75', () {
        controller.commitFraction(DraftFraction(3, 1, 2));
        controller.pushOperator(CalcOperator.add);
        controller.commitFraction(DraftFraction(0, 1, 4));

        expect(controller.calculate(), closeTo(3.75, 1e-6));
      });

      test('1/2 + 1/2 = 1.0', () {
        controller.commitFraction(DraftFraction(0, 1, 2));
        controller.pushOperator(CalcOperator.add);
        controller.commitFraction(DraftFraction(0, 1, 2));

        expect(controller.calculate(), closeTo(1.0, 1e-6));
      });

      test('2 3/4 × 4 = 11.0', () {
        controller.commitFraction(DraftFraction(2, 3, 4));
        controller.pushOperator(CalcOperator.multiply);
        controller.pushNumber(4);

        expect(controller.calculate(), closeTo(11.0, 1e-6));
      });

      test('fraction draft is committed before operator', () {
        controller.setFractionDraft(DraftFraction(3, 1, 2));
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(1);

        // Дробь должна быть автоматически скоммичена
        expect(controller.fractionDraft, isNull);
        expect(controller.calculate(), closeTo(4.5, 1e-6));
      });

      test('fraction draft is committed before calculate', () {
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);
        controller.setFractionDraft(DraftFraction(1, 1, 2));

        // Дробь должна быть автоматически скоммичена при calculate()
        expect(controller.calculate(), closeTo(3.5, 1e-6));
        expect(controller.fractionDraft, isNull);
      });
    });

    group('Feet-Inch', () {
      test('2′ 6″ + 6″ = 3′ 0″ (in meters)', () {
        controller.commitFeetInch(DraftFeetInch(2, 6));
        controller.pushOperator(CalcOperator.add);
        controller.commitFeetInch(DraftFeetInch(0, 6));

        final result = controller.calculate(); // в метрах
        // 2′ 6″ = 0.762 м, 6″ = 0.1524 м, сумма = 0.9144 м = 3′ 0″
        expect(result, closeTo(0.9144, 1e-4));
      });

      test('1′ 0″ × 2 = 2′ 0″ (in meters)', () {
        controller.commitFeetInch(DraftFeetInch(1, 0));
        controller.pushOperator(CalcOperator.multiply);
        controller.pushNumber(2);

        final result = controller.calculate(); // в метрах
        // 1′ = 0.3048 м, × 2 = 0.6096 м = 2′
        expect(result, closeTo(0.6096, 1e-4));
      });

      test('feet-inch draft is committed before operator', () {
        controller.setFeetInchDraft(DraftFeetInch(2, 6));
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(0.1524); // 6 дюймов в метрах

        // Feet-inch должен быть автоматически скоммичен
        expect(controller.feetInchDraft, isNull);
        final result = controller.calculate();
        expect(result, closeTo(0.9144, 1e-4));
      });

      test('feet-inch draft is committed before calculate', () {
        controller.pushNumber(0.3048); // 1 фут в метрах
        controller.pushOperator(CalcOperator.add);
        controller.setFeetInchDraft(DraftFeetInch(0, 6));

        // Feet-inch должен быть автоматически скоммичен при calculate()
        final result = controller.calculate();
        expect(result, closeTo(0.4572, 1e-4)); // 1′ 6″ = 0.4572 м
        expect(controller.feetInchDraft, isNull);
      });
    });

    group('Unary operations with fractions and feet-inch', () {
      test('1/x works with fraction result', () {
        controller.commitFraction(DraftFraction(0, 1, 2)); // 0.5
        controller.applyUnary(UnaryOp.inverse);

        expect(controller.calculate(), closeTo(2.0, 1e-6));
      });

      test('sqrt works with feet-inch result', () {
        controller.commitFeetInch(DraftFeetInch(0, 144)); // 144″ = 12′ = 3.6576 м
        controller.applyUnary(UnaryOp.sqrt);

        final result = controller.calculate();
        expect(result, closeTo(1.912, 1e-3)); // sqrt(3.6576) ≈ 1.912
      });
    });

    group('NumberFormatter', () {
      test('formatFraction formats correctly', () {
        expect(NumberFormatter.formatFraction(3.5), '3 1/2');
        expect(NumberFormatter.formatFraction(0.5), '1/2');
        expect(NumberFormatter.formatFraction(2.0), '2');
        expect(NumberFormatter.formatFraction(2.25), '2 1/4');
      });

      test('formatFeetInch formats correctly', () {
        final meters1 = 0.762; // 2′ 6″
        expect(NumberFormatter.formatFeetInch(meters1), '2′ 6″');

        final meters2 = 0.3048; // 1′ (точно 1 фут)
        expect(NumberFormatter.formatFeetInch(meters2), '1′');

        final meters3 = 0.9144; // 3′ (точно 3 фута)
        expect(NumberFormatter.formatFeetInch(meters3), '3′');

        final meters4 = 0.1524; // 6″ (точно 6 дюймов = 0.5 фута)
        expect(NumberFormatter.formatFeetInch(meters4), '0′ 6″');
      });
    });

    group('Mixed operations', () {
      test('fraction + decimal works', () {
        controller.commitFraction(DraftFraction(1, 1, 2)); // 1.5
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(2.5);

        expect(controller.calculate(), closeTo(4.0, 1e-6));
      });

      test('feet-inch + decimal works', () {
        controller.commitFeetInch(DraftFeetInch(1, 0)); // 0.3048 м
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(0.1524); // 6″ в метрах

        final result = controller.calculate();
        expect(result, closeTo(0.4572, 1e-4)); // 1′ 6″
      });
    });
  });
}

