import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:calc/features/calculator/domain/calculation/core/unary_op.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TokenController', () {
    late TokenController controller;

    setUp(() {
      controller = TokenController();
    });

    test('18 ÷ 6 = 3', () {
      controller.pushNumber(18);
      controller.pushOperator(CalcOperator.divide);
      controller.pushNumber(6);

      expect(controller.calculate(), 3.0);
    });

    test('2 + 3 × 4 = 14', () {
      controller.pushNumber(2);
      controller.pushOperator(CalcOperator.add);
      controller.pushNumber(3);
      controller.pushOperator(CalcOperator.multiply);
      controller.pushNumber(4);

      expect(controller.calculate(), 14.0);
    });

    test('1/x does not enter expression', () {
      controller.pushNumber(4);
      controller.applyUnary(UnaryOp.inverse);

      expect(controller.calculate(), 0.25);
    });

    group('Parentheses', () {
      test('(2 + 3) × 4 = 20', () {
        controller.pushLeftParen();
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(3);
        controller.pushRightParen();
        controller.pushOperator(CalcOperator.multiply);
        controller.pushNumber(4);

        expect(controller.calculate(), 20.0);
      });

      test('2 × (3 + 4) = 14', () {
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.multiply);
        controller.pushLeftParen();
        controller.pushNumber(3);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(4);
        controller.pushRightParen();

        expect(controller.calculate(), 14.0);
      });

      test('(2 + 3) × (4 + 5) = 45', () {
        controller.pushLeftParen();
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(3);
        controller.pushRightParen();
        controller.pushOperator(CalcOperator.multiply);
        controller.pushLeftParen();
        controller.pushNumber(4);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(5);
        controller.pushRightParen();

        expect(controller.calculate(), 45.0);
      });

      test('2(3+4) automatically inserts multiplication = 14', () {
        controller.pushNumber(2);
        controller.pushLeftParen();
        controller.pushNumber(3);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(4);
        controller.pushRightParen();

        expect(controller.calculate(), 14.0);
      });

      test('mismatched parentheses throws on calculate', () {
        controller.pushLeftParen();
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(3);

        expect(() => controller.calculate(), throwsStateError);
      });

      test('pushRightParen without left paren throws', () {
        controller.pushNumber(2);

        expect(() => controller.pushRightParen(), throwsStateError);
      });

      test('expression ending with operator throws', () {
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);

        expect(() => controller.calculate(), throwsStateError);
      });

      test('expression ending with left paren throws', () {
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);
        controller.pushLeftParen();

        expect(() => controller.calculate(), throwsStateError);
      });
    });

    group('Unary operations', () {
      test('sqrt(16) = 4', () {
        controller.pushNumber(16);
        controller.applyUnary(UnaryOp.sqrt);

        expect(controller.calculate(), 4.0);
      });

      test('negate(5) = -5', () {
        controller.pushNumber(5);
        controller.applyUnary(UnaryOp.negate);

        expect(controller.calculate(), -5.0);
      });

      test('percent(50) = 0.5', () {
        controller.pushNumber(50);
        controller.applyUnary(UnaryOp.percent);

        expect(controller.calculate(), 0.5);
      });

      test('unary on empty expression throws', () {
        expect(() => controller.applyUnary(UnaryOp.sqrt), throwsStateError);
      });

      test('unary on operator throws', () {
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);

        expect(() => controller.applyUnary(UnaryOp.sqrt), throwsStateError);
      });
    });

    group('Complex expressions', () {
      test('(2 + 3) × 4 - 1 = 19', () {
        controller.pushLeftParen();
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(3);
        controller.pushRightParen();
        controller.pushOperator(CalcOperator.multiply);
        controller.pushNumber(4);
        controller.pushOperator(CalcOperator.subtract);
        controller.pushNumber(1);

        expect(controller.calculate(), 19.0);
      });

      test('2 + 3 × (4 + 5) = 29', () {
        controller.pushNumber(2);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(3);
        controller.pushOperator(CalcOperator.multiply);
        controller.pushLeftParen();
        controller.pushNumber(4);
        controller.pushOperator(CalcOperator.add);
        controller.pushNumber(5);
        controller.pushRightParen();

        expect(controller.calculate(), 29.0);
      });
    });
  });
}

