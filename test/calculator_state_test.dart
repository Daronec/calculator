import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_pipe_functions_handler.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/services/composite_units_service.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service.dart';
import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';
import 'package:calc/features/calculator/domain/services/special_functions_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_data_service.dart';
import 'package:calc/features/calculator/domain/services/hydraulics_service.dart';
import 'package:calc/features/calculator/domain/services/fitting_radii_service.dart';
import 'package:calc/features/calculator/domain/services/angle_conversion_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_display_updater.dart';

/// Тесты для pure-логики CalculatorState
/// Не проверяют формат строк, только логику работы методов
void main() {
  group('CalculatorState Pure Logic Tests', () {
    late CalculatorState state;

    setUp(() {
      final expressionService = CalculatorExpressionService();
      final compositeUnitsService = CompositeUnitsService();
      final unitConversionService = UnitConversionService();
      final memoryService = CalculatorMemoryService();
      final functionsService = SpecialFunctionsService();
      final displayService = CalculatorDisplayService();
      final pipeBendService = PipeBendService(specialFunctions: functionsService);
      final pipeDataService = PipeDataService();
      final hydraulicsService = HydraulicsService();
      final fittingRadiiService = FittingRadiiService();
      final angleConversionService = AngleConversionService();
      final displayUpdater = CalculatorDisplayUpdater(
        compositeUnitsService: compositeUnitsService,
        displayService: displayService,
      );
      final pipeFunctionsHandler = CalculatorPipeFunctionsHandler(
        pipeBendService: pipeBendService,
        pipeDataService: pipeDataService,
        displayService: displayService,
      );

      state = CalculatorState(
        expression: ValueNotifier<String>(''),
        result: ValueNotifier<String>('0'),
        display: ValueNotifier<String>('0'),
        currentUnit: ValueNotifier<String>(''),
        leftUnitDisplay: ValueNotifier<String>(''),
        rightUnitDisplay: ValueNotifier<String>(''),
        isConversionMode: ValueNotifier<bool>(false),
        memoryIndicator: ValueNotifier<String>(''),
        error: ValueNotifier<String>(''),
        operatorBeforeComposite: ValueNotifier<String>(''),
        expressionService: expressionService,
        compositeUnitsService: compositeUnitsService,
        unitConversionService: unitConversionService,
        functionsService: functionsService,
        displayService: displayService,
        memoryService: memoryService,
        pipeBendService: pipeBendService,
        pipeDataService: pipeDataService,
        hydraulicsService: hydraulicsService,
        fittingRadiiService: fittingRadiiService,
        angleConversionService: angleConversionService,
        pipeFunctionsHandler: pipeFunctionsHandler,
        displayUpdater: displayUpdater,
      );
    });

    tearDown(() {
      state.expression.dispose();
      state.result.dispose();
      state.display.dispose();
      state.currentUnit.dispose();
      state.leftUnitDisplay.dispose();
      state.rightUnitDisplay.dispose();
      state.isConversionMode.dispose();
      state.memoryIndicator.dispose();
      state.error.dispose();
      state.operatorBeforeComposite.dispose();
    });

    group('getCurrentNumericInput', () {
      test('Должен возвращать значение из result, когда expression пусто', () {
        state.expression.value = '';
        state.result.value = '42';
        expect(state.getCurrentNumericInput(), equals(42.0));
      });

      test('Должен возвращать значение из expression, когда оно не пусто', () {
        state.expression.value = '123';
        state.result.value = '42';
        expect(state.getCurrentNumericInput(), equals(123.0));
      });

      test('Должен обрабатывать дробные числа', () {
        state.expression.value = '3.14';
        state.result.value = '10';
        expect(state.getCurrentNumericInput(), closeTo(3.14, 0.001));
      });

      test('Должен удалять символы градусов из result', () {
        state.expression.value = '';
        state.result.value = '45°';
        expect(state.getCurrentNumericInput(), equals(45.0));
      });

      test('Должен обрабатывать ошибки как 0', () {
        state.expression.value = '';
        state.result.value = 'Ошибка';
        expect(state.getCurrentNumericInput(), equals(0.0));
      });

      test('Должен обрабатывать пустой result как 0', () {
        state.expression.value = '';
        state.result.value = '';
        expect(state.getCurrentNumericInput(), equals(0.0));
      });
    });

    group('getCurrentValueFromExpression', () {
      test('Должен извлекать простое число из expression', () {
        state.expression.value = '42';
        expect(state.getCurrentValueFromExpression(), equals(42.0));
      });

      test('Должен извлекать последнее число из выражения с оператором', () {
        state.expression.value = '10 + 5';
        expect(state.getCurrentValueFromExpression(), equals(5.0));
      });

      test('Должен извлекать последнее число из выражения с умножением', () {
        state.expression.value = '2 * 3';
        expect(state.getCurrentValueFromExpression(), equals(3.0));
      });
    });

    group('formatResult', () {
      test('Должен форматировать целое число без .0', () {
        expect(state.formatResult(5.0), equals('5'));
      });

      test('Должен форматировать дробное число', () {
        expect(state.formatResult(5.5), equals('5.5'));
      });

      test('Должен форматировать отрицательное число', () {
        expect(state.formatResult(-5.0), equals('-5'));
      });
    });

    group('formatNumberForExpression', () {
      test('Должен форматировать целое число как int', () {
        expect(state.formatNumberForExpression(5.0), equals('5'));
      });

      test('Должен форматировать дробное число как double', () {
        expect(state.formatNumberForExpression(5.5), equals('5.5'));
      });
    });

    group('setError', () {
      test('Должен устанавливать сообщение об ошибке', () {
        state.setError('Тестовая ошибка');
        expect(state.error.value, equals('Тестовая ошибка'));
        expect(state.currentUnit.value, equals(''));
        expect(state.leftUnitDisplay.value, equals(''));
        expect(state.rightUnitDisplay.value, equals(''));
      });
    });

    group('clearError', () {
      test('Должен очищать ошибку, если она установлена', () {
        state.setError('Ошибка');
        state.clearError();
        expect(state.error.value, equals(''));
      });

      test('Не должен изменять пустую ошибку', () {
        state.clearError();
        expect(state.error.value, equals(''));
      });
    });

    group('clearExpression', () {
      test('Должен очищать expression', () {
        state.expression.value = '2 + 3';
        state.result.value = '5';
        state.clearExpression();
        expect(state.expression.value, equals(''));
      });
    });

    group('clearAll', () {
      test('Должен очищать все состояние калькулятора', () {
        state.expression.value = '2 + 3';
        state.result.value = '5';
        state.currentUnit.value = 'feet';
        state.leftUnitDisplay.value = 'Feet';
        state.rightUnitDisplay.value = 'Inch';
        state.isConversionMode.value = true;
        state.error.value = 'Ошибка';

        state.clearAll();

        expect(state.expression.value, equals(''));
        expect(state.result.value, equals('0'));
        expect(state.currentUnit.value, equals(''));
        expect(state.leftUnitDisplay.value, equals(''));
        expect(state.rightUnitDisplay.value, equals(''));
        expect(state.isConversionMode.value, equals(false));
        expect(state.error.value, equals(''));
        expect(state.savedExpressionForCalculation, equals(''));
      });
    });

    group('updateMemoryIndicator', () {
      test('Должен устанавливать M, когда есть значение в памяти', () {
        state.memoryService.storeToMemory('42', 'feet');
        state.updateMemoryIndicator();
        expect(state.memoryIndicator.value, equals('M'));
      });

      test('Должен очищать индикатор, когда памяти нет', () {
        state.memoryService.clearMemory();
        state.updateMemoryIndicator();
        expect(state.memoryIndicator.value, equals(''));
      });
    });
  });
}
