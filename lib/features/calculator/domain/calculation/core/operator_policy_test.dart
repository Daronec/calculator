import 'package:calc/core/units/quantities/temperature.dart';
import 'package:calc/features/calculator/domain/calculation/core/calc_context.dart';
import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/core/operator_policy.dart';
import 'package:calc/features/calculator/domain/calculation/units/physical_quantity_kind.dart';
import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_physical_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OperatorPolicy', () {
    test('scalar allows all operations', () {
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.add,
          PhysicalQuantityKind.scalar,
        ),
        isTrue,
      );
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.subtract,
          PhysicalQuantityKind.scalar,
        ),
        isTrue,
      );
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.multiply,
          PhysicalQuantityKind.scalar,
        ),
        isTrue,
      );
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.divide,
          PhysicalQuantityKind.scalar,
        ),
        isTrue,
      );
    });

    test('temperature forbids addition', () {
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.add,
          PhysicalQuantityKind.temperature,
        ),
        isFalse,
      );
    });

    test('temperature allows subtraction', () {
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.subtract,
          PhysicalQuantityKind.temperature,
        ),
        isTrue,
      );
    });

    test('temperature forbids multiplication', () {
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.multiply,
          PhysicalQuantityKind.temperature,
        ),
        isFalse,
      );
    });

    test('temperature forbids division', () {
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.divide,
          PhysicalQuantityKind.temperature,
        ),
        isFalse,
      );
    });

    test('temperatureDelta allows all operations', () {
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.add,
          PhysicalQuantityKind.temperatureDelta,
        ),
        isTrue,
      );
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.subtract,
          PhysicalQuantityKind.temperatureDelta,
        ),
        isTrue,
      );
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.multiply,
          PhysicalQuantityKind.temperatureDelta,
        ),
        isTrue,
      );
      expect(
        OperatorPolicy.isOperatorAllowed(
          CalcOperator.divide,
          PhysicalQuantityKind.temperatureDelta,
        ),
        isTrue,
      );
    });

    test('getErrorMessage returns message for forbidden operations', () {
      final msg = OperatorPolicy.getErrorMessage(
        CalcOperator.add,
        PhysicalQuantityKind.temperature,
      );
      expect(msg, isNotNull);
      expect(msg, contains('Сложение абсолютных температур'));
    });

    test('getErrorMessage returns null for allowed operations', () {
      final msg = OperatorPolicy.getErrorMessage(
        CalcOperator.subtract,
        PhysicalQuantityKind.temperature,
      );
      expect(msg, isNull);
    });
  });

  group('UnitPhysicalKind extension', () {
    test('temperature unit has temperature kind', () {
      expect(
        TemperatureUnits.celsius.physicalKind,
        PhysicalQuantityKind.temperature,
      );
      expect(
        TemperatureUnits.fahrenheit.physicalKind,
        PhysicalQuantityKind.temperature,
      );
      expect(
        TemperatureUnits.kelvin.physicalKind,
        PhysicalQuantityKind.temperature,
      );
    });
  });

  group('CalcContext', () {
    test('initially scalar', () {
      final context = CalcContext();
      expect(context.currentKind, PhysicalQuantityKind.scalar);
    });

    test('updateFromUnit updates kind', () {
      final context = CalcContext();
      context.updateFromUnit(TemperatureUnits.celsius);
      expect(context.currentKind, PhysicalQuantityKind.temperature);
    });

    test('reset returns to scalar', () {
      final context = CalcContext();
      context.updateFromUnit(TemperatureUnits.celsius);
      context.reset();
      expect(context.currentKind, PhysicalQuantityKind.scalar);
    });
  });

  group('TokenController - Operator Policy', () {
    test('pushOperator throws on forbidden operation for temperature', () {
      final controller = TokenController();
      controller.pushNumber(273.15); // 0 °C в Кельвинах
      controller.setDisplayUnit(TemperatureUnits.celsius);

      // Попытка сложить абсолютные температуры должна вызвать ошибку
      expect(
        () => controller.pushOperator(CalcOperator.add),
        throwsStateError,
      );
    });

    test('pushOperator allows subtraction for temperature', () {
      final controller = TokenController();
      controller.pushNumber(273.15); // 0 °C
      controller.setDisplayUnit(TemperatureUnits.celsius);

      // Вычитание абсолютных температур разрешено (T1 - T2 = ΔT)
      expect(
        () => controller.pushOperator(CalcOperator.subtract),
        returnsNormally,
      );
    });

    test('context resets after calculate', () {
      final controller = TokenController();
      controller.pushNumber(273.15);
      controller.setDisplayUnit(TemperatureUnits.celsius);
      expect(controller.context.currentKind, PhysicalQuantityKind.temperature);

      controller.calculate();
      expect(controller.context.currentKind, PhysicalQuantityKind.scalar);
    });

    test('applyUnit updates context', () {
      final controller = TokenController();
      controller.pushNumber(273.15);
      controller.setDisplayUnit(TemperatureUnits.celsius);

      controller.applyUnit(TemperatureUnits.celsius, TemperatureUnits.fahrenheit);
      expect(controller.context.currentKind, PhysicalQuantityKind.temperature);
    });
  });
}
