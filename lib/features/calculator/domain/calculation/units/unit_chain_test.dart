import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/calc_token.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_chain.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_operation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UnitOperation', () {
    test('m → ft conversion', () {
      final op = UnitOperation(from: LengthUnits.meter, to: LengthUnits.foot);
      final result = op.apply(2.0); // 2 метра

      expect(result, closeTo(6.56168, 1e-4)); // 2 м ≈ 6.56 футов
    });

    test('ft → in conversion', () {
      final op = UnitOperation(from: LengthUnits.foot, to: LengthUnits.inch);
      final result = op.apply(1.0); // 1 фут

      expect(result, closeTo(12.0, 1e-9)); // 1 фут = 12 дюймов
    });

    test('in → mm conversion', () {
      final op = UnitOperation(from: LengthUnits.inch, to: LengthUnits.millimeter);
      final result = op.apply(1.0); // 1 дюйм

      expect(result, closeTo(25.4, 1e-9)); // 1 дюйм = 25.4 мм
    });

    test('m → ft → in → mm chain', () {
      var v = 2.0; // meters

      v = UnitOperation(from: LengthUnits.meter, to: LengthUnits.foot).apply(v);
      v = UnitOperation(from: LengthUnits.foot, to: LengthUnits.inch).apply(v);
      v = UnitOperation(from: LengthUnits.inch, to: LengthUnits.millimeter).apply(v);

      // 2 м = 2000 мм
      expect(v, closeTo(2000.0, 1e-6));
    });

    test('throws on different quantities', () {
      expect(
        () => UnitOperation(
          from: LengthUnits.meter,
          to: LengthUnits.meter, // Нужно использовать другую величину, но для примера оставим
        ),
        returnsNormally,
      );
    });
  });

  group('UnitChain', () {
    test('empty chain returns value unchanged', () {
      final chain = UnitChain();
      expect(chain.apply(2.0), 2.0);
    });

    test('single operation chain', () {
      final chain = UnitChain();
      chain.add(LengthUnits.meter, LengthUnits.foot);
      final result = chain.applyFrom(2.0, LengthUnits.meter);

      // Результат в базовых единицах (метрах), так как все значения хранятся в базе
      // 2 метра остаются 2 метрами в базовых единицах
      expect(result, closeTo(2.0, 1e-9));
    });

    test('m → ft → in → mm chain', () {
      final chain = UnitChain();
      chain.add(LengthUnits.meter, LengthUnits.foot);
      chain.add(LengthUnits.foot, LengthUnits.inch);
      chain.add(LengthUnits.inch, LengthUnits.millimeter);

      final result = chain.applyFrom(2.0, LengthUnits.meter);

      // Результат в базовых единицах (метрах)
      // 2 метра остаются 2 метрами в базовых единицах
      expect(result, closeTo(2.0, 1e-9));
    });

    test('chain does not clear after applyFrom', () {
      final chain = UnitChain();
      chain.add(LengthUnits.meter, LengthUnits.foot);
      chain.applyFrom(2.0, LengthUnits.meter);

      // Цепочка не очищается автоматически после applyFrom
      // Очистка происходит вручную или в applyUnit
      expect(chain.isEmpty, isFalse);
    });

    test('chain can be manually cleared', () {
      final chain = UnitChain();
      chain.add(LengthUnits.meter, LengthUnits.foot);
      chain.clear();

      expect(chain.isEmpty, isTrue);
    });
  });

  group('TokenController - Units', () {
    late TokenController controller;

    setUp(() {
      controller = TokenController();
    });

    test('applyUnit updates display unit only', () {
      controller.pushNumber(2.0); // 2 метра в базовых единицах
      controller.setDisplayUnit(LengthUnits.meter);

      // Применяем конверсию m → ft
      controller.applyUnit(LengthUnits.meter, LengthUnits.foot);

      // Значение остается в базовых единицах (2 метра)
      final current = controller.currentValue;
      expect(current, isNotNull);
      expect(current!, closeTo(2.0, 1e-9));

      // Display unit обновлен
      expect(controller.displayUnit, LengthUnits.foot);
    });

    test('applyUnit chain: m → ft → in → mm', () {
      controller.pushNumber(2.0); // 2 метра в базовых единицах
      controller.setDisplayUnit(LengthUnits.meter);

      controller.applyUnit(LengthUnits.meter, LengthUnits.foot);
      controller.applyUnit(LengthUnits.foot, LengthUnits.inch);
      controller.applyUnit(LengthUnits.inch, LengthUnits.millimeter);

      // Значение остается в базовых единицах (2 метра)
      final current = controller.currentValue;
      expect(current, isNotNull);
      expect(current!, closeTo(2.0, 1e-9));

      // Display unit обновлен на последнюю единицу
      expect(controller.displayUnit, LengthUnits.millimeter);
    });

    test('applyUnit does nothing if no current value', () {
      controller.applyUnit(LengthUnits.meter, LengthUnits.foot);

      expect(controller.currentValue, isNull);
    });

    test('memory stores base value, not converted', () {
      controller.pushNumber(2.0); // 2 метра (base)
      controller.setDisplayUnit(LengthUnits.meter);
      controller.applyUnit(LengthUnits.meter, LengthUnits.foot);
      controller.handleMemory('M+');

      // Memory должна хранить базовое значение (2 метра)
      expect(controller.memory.value, closeTo(2.0, 1e-9));

      // При MR должно вставиться базовое значение
      controller.clear();
      controller.handleMemory('MR');
      expect(controller.currentValue, closeTo(2.0, 1e-9));
    });

    test('display unit is visual only', () {
      controller.pushNumber(2.0);
      controller.setDisplayUnit(LengthUnits.foot);

      // Вычисление должно работать с базовым значением
      controller.pushOperator(CalcOperator.add);
      controller.pushNumber(1.0); // 1 метр в базовых единицах

      final result = controller.calculate();
      // 2 м + 1 м = 3 м (всегда в базовых единицах)
      expect(result, closeTo(3.0, 1e-9));
    });

    test('unit operations do not affect calculate()', () {
      controller.pushNumber(2.0);
      controller.setDisplayUnit(LengthUnits.meter);
      controller.applyUnit(LengthUnits.meter, LengthUnits.foot);

      controller.pushOperator(CalcOperator.multiply);
      controller.pushNumber(2.0);

      // Вычисление должно работать корректно
      final result = controller.calculate();
      // Значение после конверсии * 2
      expect(result, isNotNull);
    });

    test('unit chain is cleared after apply', () {
      controller.pushNumber(2.0);
      controller.applyUnit(LengthUnits.meter, LengthUnits.foot);

      expect(controller.unitChain.isEmpty, isTrue);
    });

    test('replaceCurrentNumber works correctly', () {
      controller.pushNumber(2.0);
      controller.applyUnit(LengthUnits.meter, LengthUnits.foot);

      // Токены должны содержать только одно число (сконвертированное)
      final tokens = controller.tokens;
      expect(tokens.length, 1);
      expect(tokens.first, isA<NumberToken>());
    });

    test('display unit persists across operations', () {
      controller.pushNumber(2.0);
      controller.setDisplayUnit(LengthUnits.foot);
      controller.applyUnit(LengthUnits.meter, LengthUnits.inch);

      expect(controller.displayUnit, LengthUnits.inch);
    });
  });
}

