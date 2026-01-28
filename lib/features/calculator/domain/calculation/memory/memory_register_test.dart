import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/calc_token.dart';
import 'package:calc/features/calculator/domain/calculation/memory/memory_register.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MemoryRegister', () {
    late MemoryRegister memory;

    setUp(() {
      memory = MemoryRegister();
    });

    test('initially empty', () {
      expect(memory.hasValue, isFalse);
      expect(memory.value, 0.0);
    });

    test('store sets value', () {
      memory.store(42.0);
      expect(memory.hasValue, isTrue);
      expect(memory.value, 42.0);
    });

    test('clear resets memory', () {
      memory.store(42.0);
      memory.clear();
      expect(memory.hasValue, isFalse);
      expect(memory.value, 0.0);
    });

    test('add to empty memory stores value', () {
      memory.add(10.0);
      expect(memory.hasValue, isTrue);
      expect(memory.value, 10.0);
    });

    test('add to existing memory adds value', () {
      memory.store(5.0);
      memory.add(3.0);
      expect(memory.value, 8.0);
    });

    test('subtract from empty memory stores negative', () {
      memory.subtract(10.0);
      expect(memory.hasValue, isTrue);
      expect(memory.value, -10.0);
    });

    test('subtract from existing memory subtracts value', () {
      memory.store(10.0);
      memory.subtract(3.0);
      expect(memory.value, 7.0);
    });

    test('multiple operations', () {
      memory.add(10.0);
      memory.add(5.0);
      memory.subtract(3.0);
      expect(memory.value, 12.0);
    });
  });

  group('TokenController - Memory', () {
    late TokenController controller;

    setUp(() {
      controller = TokenController();
    });

    test('MC clears memory', () {
      controller.memory.store(42.0);
      controller.handleMemory('MC');
      expect(controller.memory.hasValue, isFalse);
    });

    test('M+ adds current value after calculate', () {
      controller.pushNumber(10);
      final result1 = controller.calculate();
      controller.handleMemory('M+');

      expect(controller.memory.value, result1);

      controller.clear(); // Очищаем перед новым выражением
      controller.pushNumber(5);
      final result2 = controller.calculate();
      controller.handleMemory('M+');

      expect(controller.memory.value, result1 + result2);
    });

    test('M- subtracts current value', () {
      controller.pushNumber(10);
      final result1 = controller.calculate();
      controller.handleMemory('M+');

      controller.clear(); // Очищаем перед новым выражением
      controller.pushNumber(3);
      final result2 = controller.calculate();
      controller.handleMemory('M-');

      expect(controller.memory.value, result1 - result2);
    });

    test('MR inserts number from memory', () {
      controller.memory.store(3.0);
      controller.pushNumber(2);
      controller.pushOperator(CalcOperator.multiply);
      controller.handleMemory('MR');

      expect(controller.calculate(), 6.0);
    });

    test('MR inserts multiplication if last token is number', () {
      controller.memory.store(3.0);
      controller.pushNumber(2);
      controller.handleMemory('MR');

      // Должно быть: 2 × 3
      final tokens = controller.tokens;
      expect(tokens.length, 3);
      expect(tokens[0] is NumberToken && (tokens[0] as NumberToken).value == 2, isTrue);
      expect(tokens[1] is OperatorToken && (tokens[1] as OperatorToken).op == CalcOperator.multiply, isTrue);
      expect(tokens[2] is NumberToken && (tokens[2] as NumberToken).value == 3, isTrue);
    });

    test('MR does nothing if memory is empty', () {
      controller.pushNumber(2);
      controller.handleMemory('MR');

      // Токены не должны измениться
      expect(controller.tokens.length, 1);
    });

    test('M+ uses last result', () {
      controller.pushNumber(10);
      controller.pushOperator(CalcOperator.add);
      controller.pushNumber(5);
      final result = controller.calculate();

      controller.handleMemory('M+');
      expect(controller.memory.value, result);
    });

    test('M+ uses current number if no result', () {
      controller.pushNumber(42);
      controller.handleMemory('M+');
      expect(controller.memory.value, 42.0);
    });

    test('M+ does nothing if no value available', () {
      controller.handleMemory('M+');
      expect(controller.memory.hasValue, isFalse);
    });

    test('memory operations do not affect expression', () {
      controller.pushNumber(2);
      controller.pushOperator(CalcOperator.add);
      controller.pushNumber(3);
      controller.handleMemory('M+');

      // Выражение не должно измениться
      expect(controller.calculate(), 5.0);
    });

    test('MR resets last result and inserts number', () {
      controller.pushNumber(10);
      controller.calculate();
      controller.memory.store(5.0);
      controller.clear(); // Очищаем перед MR
      controller.handleMemory('MR');

      // После MR число из памяти вставлено в токены
      expect(controller.currentValue, 5.0);
      // Проверяем, что можно продолжить выражение
      controller.pushOperator(CalcOperator.add);
      controller.pushNumber(2);
      expect(controller.calculate(), 7.0);
    });

    test('complex memory workflow', () {
      // 10 + 5 = 15, M+
      controller.pushNumber(10);
      controller.pushOperator(CalcOperator.add);
      controller.pushNumber(5);
      final result1 = controller.calculate();
      controller.handleMemory('M+');
      expect(controller.memory.value, result1);

      // 3 × 2 = 6, M+
      controller.clear();
      controller.pushNumber(3);
      controller.pushOperator(CalcOperator.multiply);
      controller.pushNumber(2);
      final result2 = controller.calculate();
      controller.handleMemory('M+');
      expect(controller.memory.value, result1 + result2);

      // 7, M-
      controller.clear();
      controller.pushNumber(7);
      final result3 = controller.calculate();
      controller.handleMemory('M-');
      expect(controller.memory.value, result1 + result2 - result3);

      // MR × 2 = (memory value) × 2
      controller.clear();
      controller.handleMemory('MR');
      controller.pushOperator(CalcOperator.multiply);
      controller.pushNumber(2);
      final expected = (result1 + result2 - result3) * 2;
      expect(controller.calculate(), expected);
    });
  });
}

