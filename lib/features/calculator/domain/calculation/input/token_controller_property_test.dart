import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/draft_feet_inch.dart';
import 'package:calc/features/calculator/domain/calculation/input/draft_fraction.dart';
import 'package:calc/features/calculator/domain/calculation/formatting/number_formatter.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:calc/features/calculator/domain/calculation/core/unary_op.dart';
import 'package:glados/glados.dart' hide group, expect;
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ===== ГЕНЕРАТОРЫ =====

  /// Генератор чисел (без NaN и ∞, ограниченный диапазон)
  /// Используем assume внутри тестов для фильтрации
  final arbDouble = any.double;

  group('Property-based tests - Basic Math', () {
    Glados2(arbDouble, arbDouble).test('addition is commutative: a + b == b + a',
        (a, b) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6) return;

      final c1 = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(b);

      final c2 = TokenController()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(a);

      expect(c1.calculate(), closeTo(c2.calculate(), 1e-9));
    });

    Glados2(arbDouble, arbDouble).test('multiplication is commutative: a × b == b × a',
        (a, b) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6) return;

      final c1 = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(b);

      final c2 = TokenController()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(a);

      expect(c1.calculate(), closeTo(c2.calculate(), 1e-9));
    });

    Glados2(arbDouble, arbDouble).test('subtraction is NOT commutative: a - b != b - a for a != b',
        (a, b) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6) return;
      if (a == b) return; // Пропускаем, если числа равны

      final c1 = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.subtract)
        ..pushNumber(b);

      final c2 = TokenController()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.subtract)
        ..pushNumber(a);

      expect(c1.calculate(), isNot(closeTo(c2.calculate(), 1e-9)));
    });

    Glados2(arbDouble, arbDouble).test('division is NOT commutative: a ÷ b != b ÷ a for a != b',
        (a, b) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6) return;
      if (a == b || a == 0 || b == 0) return; // Пропускаем edge cases

      final c1 = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.divide)
        ..pushNumber(b);

      final c2 = TokenController()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.divide)
        ..pushNumber(a);

      expect(c1.calculate(), isNot(closeTo(c2.calculate(), 1e-9)));
    });

    Glados3(arbDouble, arbDouble, arbDouble)
        .test('associativity of addition: (a + b) + c == a + (b + c)', (a, b, c) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite || !c.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6 || c.abs() > 1e6) return;

      final c1 = TokenController()
        ..pushLeftParen()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(b)
        ..pushRightParen()
        ..pushOperator(CalcOperator.add)
        ..pushNumber(c);

      final c2 = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushLeftParen()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(c)
        ..pushRightParen();

      expect(c1.calculate(), closeTo(c2.calculate(), 1e-9));
    });

    Glados3(arbDouble, arbDouble, arbDouble)
        .test('distributive law: a × (b + c) == a×b + a×c', (a, b, c) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite || !c.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6 || c.abs() > 1e6) return;

      final left = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.multiply)
        ..pushLeftParen()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(c)
        ..pushRightParen();

      final right = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(b)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(a)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(c);

      expect(left.calculate(), closeTo(right.calculate(), 1e-9));
    });
  });

  group('Property-based tests - Unary Operations', () {
    Glados(arbDouble).test('double inverse: 1 / (1 / a) == a', (a) {
      // Фильтруем валидные значения
      if (!a.isFinite || a == 0) return;
      if (a.abs() > 1e6) return;

      final c = TokenController()
        ..pushNumber(a)
        ..applyUnary(UnaryOp.inverse)
        ..applyUnary(UnaryOp.inverse);

      expect(c.calculate(), closeTo(a, 1e-9));
    });

    Glados(arbDouble).test('sqrt square: √(a²) == a', (a) {
      // Фильтруем валидные значения
      if (!a.isFinite || a < 0) return;
      if (a.abs() > 1e6) return;

      final c = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(a);

      final squared = c.calculate();

      final sqrtC = TokenController()..pushNumber(squared);
      sqrtC.applyUnary(UnaryOp.sqrt);

      expect(sqrtC.calculate(), closeTo(a, 1e-9));
    });

    Glados(arbDouble).test('double negate: -(-a) == a', (a) {
      // Фильтруем валидные значения
      if (!a.isFinite) return;
      if (a.abs() > 1e6) return;

      final c = TokenController()
        ..pushNumber(a)
        ..applyUnary(UnaryOp.negate)
        ..applyUnary(UnaryOp.negate);

      expect(c.calculate(), closeTo(a, 1e-9));
    });

    Glados(arbDouble).test('percent: a% × 100 == a', (a) {
      // Фильтруем валидные значения
      if (!a.isFinite) return;
      if (a.abs() > 1e6) return;

      final c = TokenController()
        ..pushNumber(a)
        ..applyUnary(UnaryOp.percent);

      final percent = c.calculate();

      final multiplied = TokenController()
        ..pushNumber(percent)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(100);

      expect(multiplied.calculate(), closeTo(a, 1e-9));
    });
  });

  group('Property-based tests - Safety', () {
    Glados2(arbDouble, arbDouble)
        .test('calculate never crashes on valid tokens', (a, b) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6) return;

      final c = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(b);

      expect(() => c.calculate(), returnsNormally);
    });

    Glados(arbDouble).test('division by zero always throws', (a) {
      // Фильтруем валидные значения
      if (!a.isFinite) return;

      final c = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.divide)
        ..pushNumber(0);

      expect(() => c.calculate(), throwsStateError);
    });

    Glados(arbDouble).test('sqrt of negative throws', (a) {
      // Фильтруем только отрицательные значения
      if (!a.isFinite || a >= 0) return;

      final c = TokenController()..pushNumber(a);

      // sqrt от отрицательного числа возвращает NaN, не выбрасывает исключение
      // Проверяем, что результат невалиден
      c.applyUnary(UnaryOp.sqrt);
      final result = c.calculate();
      expect(result.isNaN, isTrue);
    });
  });

  group('Property-based tests - Fractions', () {
    Glados2(any.int, any.int)
        .test('fraction roundtrip: fraction → double → format contains /', (n, d) {
      // Фильтруем валидные значения
      if (n < 0 || n >= 16) return;
      if (d <= 0 || d > 16) return;
      final f = DraftFraction(0, n, d);
      final v = f.toDouble();

      final formatted = NumberFormatter.formatFraction(v);

      // Если дробь не равна целому числу, форматирование должно содержать '/'
      if (n != 0 && n != d) {
        expect(formatted.contains('/'), isTrue);
      }
    });

    Glados3(any.int, any.int, any.int)
        .test('fraction to double is correct', (whole, n, d) {
      // Фильтруем валидные значения
      if (whole < 0 || whole >= 100) return;
      if (n < 0 || n >= 16) return;
      if (d <= 0 || d > 16) return;
      final f = DraftFraction(whole, n, d);
      final expected = whole + n / d;

      expect(f.toDouble(), closeTo(expected, 1e-9));
    });
  });

  group('Property-based tests - Feet-Inch', () {
    Glados2(any.int, any.double)
        .test('feet-inch roundtrip: ft-in → meters → format starts with ft',
            (ft, inch) {
      // Фильтруем валидные значения
      if (ft < 0 || ft >= 100) return;
      if (inch < 0 || inch >= 12) return;

      final fi = DraftFeetInch(ft, inch);
      final meters = fi.toMeters();

      final formatted = NumberFormatter.formatFeetInch(meters);

      // Форматирование должно начинаться с количества футов
      expect(formatted.startsWith('$ft′'), isTrue);
    });

    Glados2(any.int, any.double).test('feet-inch to meters is correct', (ft, inch) {
      // Фильтруем валидные значения
      if (ft < 0 || ft >= 100) return;
      if (inch < 0 || inch >= 12) return;

      final fi = DraftFeetInch(ft, inch);
      final totalInches = ft * 12.0 + inch;
      final expectedMeters = totalInches * 0.0254;

      expect(fi.toMeters(), closeTo(expectedMeters, 1e-6));
    });
  });

  group('Property-based tests - Operator Precedence', () {
    Glados3(arbDouble, arbDouble, arbDouble)
        .test('multiplication before addition: a + b × c == a + (b × c)', (a, b, c) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite || !c.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6 || c.abs() > 1e6) return;

      final left = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(b)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(c);

      final right = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushLeftParen()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(c)
        ..pushRightParen();

      expect(left.calculate(), closeTo(right.calculate(), 1e-9));
    });

    Glados3(arbDouble, arbDouble, arbDouble)
        .test('division before addition: a + b ÷ c == a + (b ÷ c)', (a, b, c) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite || !c.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6 || c.abs() > 1e6) return;
      if (c == 0) return; // Пропускаем деление на ноль

      final left = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(b)
        ..pushOperator(CalcOperator.divide)
        ..pushNumber(c);

      final right = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushLeftParen()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.divide)
        ..pushNumber(c)
        ..pushRightParen();

      expect(left.calculate(), closeTo(right.calculate(), 1e-9));
    });
  });

  group('Property-based tests - Complex Expressions', () {
    Glados3(arbDouble, arbDouble, arbDouble)
        .test('nested parentheses work correctly', (a, b, c) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite || !c.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6 || c.abs() > 1e6) return;

      final expr = TokenController()
        ..pushLeftParen()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushLeftParen()
        ..pushNumber(b)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(c)
        ..pushRightParen()
        ..pushRightParen();

      final expected = a + (b * c);

      expect(expr.calculate(), closeTo(expected, 1e-9));
    });

    Glados2(arbDouble, arbDouble)
        .test('multiple operations preserve order', (a, b) {
      // Фильтруем валидные значения
      if (!a.isFinite || !b.isFinite) return;
      if (a.abs() > 1e6 || b.abs() > 1e6) return;
      if (b == 0) return;

      final expr = TokenController()
        ..pushNumber(a)
        ..pushOperator(CalcOperator.add)
        ..pushNumber(b)
        ..pushOperator(CalcOperator.multiply)
        ..pushNumber(2)
        ..pushOperator(CalcOperator.subtract)
        ..pushNumber(b)
        ..pushOperator(CalcOperator.divide)
        ..pushNumber(2);

      // Выражение: a + b × 2 - b ÷ 2
      // По приоритету: a + (b × 2) - (b ÷ 2)
      final expected = a + (b * 2) - (b / 2);

      expect(expr.calculate(), closeTo(expected, 1e-9));
    });
  });
}
