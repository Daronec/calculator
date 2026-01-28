import 'package:calc/core/units/unit.dart';
import 'package:calc/core/units/quantity.dart';
import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:calc/features/calculator/domain/entities/calc_button_config.dart';
import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';
import 'package:calc/features/calculator/domain/routing/calc_button_router.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/button_routing_context.dart';
import 'package:flutter_test/flutter_test.dart';

/// Spy-контроллер для отслеживания вызовов методов
class SpyCalcButtonController implements CalcButtonController {
  final List<String> calls = [];

  @override
  void handleDigit(String text) {
    calls.add('digit:$text');
  }

  @override
  void handleOperator(String text) {
    calls.add('operator:$text');
  }

  @override
  void handleUnaryFunction(String text) {
    calls.add('unary:$text');
  }

  @override
  void handleConstant(String text) {
    calls.add('constant:$text');
  }

  @override
  Future<void> handleService(String text) async {
    calls.add('service:$text');
  }

  @override
  void handleUnit(Unit unit) {
    calls.add('unit:${unit.symbol}');
  }

  @override
  void handleSpecialFunction(String text) {
    calls.add('special:$text');
  }

  @override
  void handleMemory(String text) {
    calls.add('memory:$text');
  }

  @override
  void calculateFromRouter() {
    calls.add('equals');
  }

  @override
  void handleClear(String command) {
    calls.add('clear:$command');
  }
}

/// Fake Unit для тестов
class FakeUnit implements Unit {
  @override
  final String symbol;
  @override
  final String id;
  @override
  final Quantity quantity;
  @override
  final double toBase;

  FakeUnit(
    this.symbol, {
    this.id = '',
    Quantity? quantity,
    this.toBase = 1.0,
  }) : quantity = quantity ?? Quantity.volume;

  @override
  String toString() => symbol;

  @override
  double convertToBase(double value) => value * toBase;

  @override
  double convertFromBase(double baseValue) => baseValue / toBase;
}

/// Helper для создания ButtonRoutingContext
ButtonRoutingContext ctx({
  required CalcButtonConfig button,
  InputMode inputMode = InputMode.normal,
  bool isSecondary = false,
  bool isLongPress = false,
}) {
  return ButtonRoutingContext(
    button: button.toEntity(),
    inputMode: inputMode,
    isSecondary: isSecondary,
    isLongPress: isLongPress,
  );
}

void main() {
  group('CalcButtonRouter - контрактные тесты маршрутизации', () {
    late SpyCalcButtonController controller;

    setUp(() {
      controller = SpyCalcButtonController();
    });

    group('Digit routing', () {
      test('Digit routes to handleDigit', () async {
        final button = CalcButtonConfig(
          mainText: '5',
          secondText: '',
          mainKind: CalcButtonKind.digit,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['digit:5']);
      });
    });

    group('Operator routing', () {
      test('Operator routes to handleOperator', () async {
        final button = CalcButtonConfig(
          mainText: '+',
          secondText: '',
          mainKind: CalcButtonKind.operator,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['operator:+']);
      });

      test('🔥 КРИТИЧЕСКИ ВАЖНО: Opening parenthesis routes as operator', () async {
        final button = CalcButtonConfig(
          mainText: '(',
          secondText: 'Flow',
          mainKind: CalcButtonKind.operator,
          secondaryKind: CalcButtonKind.specialFunction,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['operator:(']);
      });

      test('🔥 КРИТИЧЕСКИ ВАЖНО: Closing parenthesis routes as operator', () async {
        final button = CalcButtonConfig(
          mainText: ')',
          secondText: 'Velocity',
          mainKind: CalcButtonKind.operator,
          secondaryKind: CalcButtonKind.specialFunction,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['operator:)']);
      });
    });

    group('Unary function routing', () {
      test('Unary function routes correctly', () async {
        final button = CalcButtonConfig(
          mainText: '√',
          secondText: '',
          mainKind: CalcButtonKind.unaryFunction,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['unary:√']);
      });
    });

    group('Constant routing', () {
      test('Constant routes to handleConstant', () async {
        final button = CalcButtonConfig(
          mainText: 'π',
          secondText: '',
          mainKind: CalcButtonKind.constant,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['constant:π']);
      });
    });

    group('Equals routing', () {
      test('Equals routes to calculate', () async {
        final button = CalcButtonConfig(
          mainText: '=',
          secondText: 'Tape',
          mainKind: CalcButtonKind.equals,
          secondaryKind: CalcButtonKind.service,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['equals']);
      });
    });

    group('Service routing', () {
      test('Service routes to handleService', () async {
        final button = CalcButtonConfig(
          mainText: 'Conv',
          secondText: ' ',
          mainKind: CalcButtonKind.service,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['service:Conv']);
      });
    });

    group('Unit routing in Conv mode', () {
      test('🔥 КРИТИЧЕСКИ ВАЖНО: Unit routes to handleUnit in Conv mode', () async {
        // Имитируем кнопку "8 | gallons" в Conv-режиме
        // В Conv-режиме unit должен обрабатываться даже если isSecondary=false
        final button = CalcButtonConfig(
          mainText: '8',
          secondText: 'gallons',
          mainKind: CalcButtonKind.digit,
          secondaryKind: CalcButtonKind.unit,
          style: CalcButtonsTable.defaultStyle,
        );

        // В Conv-режиме unit должен активироваться автоматически
        await CalcButtonRouter.routeWithContext(
          ctx(
            button: button,
            inputMode: InputMode.unitConversion,
            isSecondary: false,
          ),
          controller,
        );

        // Проверяем, что был вызов handleUnit (символ может быть разным в зависимости от ButtonUnitMapper)
        expect(controller.calls.length, greaterThan(0));
        expect(
          controller.calls.any((call) => call.startsWith('unit:')),
          true,
          reason: 'В Conv-режиме unit-кнопка должна вызывать handleUnit',
        );
      });
    });

    group('Secondary function routing', () {
      test('Secondary function routes when allowed (long-press)', () async {
        final button = CalcButtonConfig(
          mainText: '÷',
          secondText: '1/x',
          mainKind: CalcButtonKind.operator,
          secondaryKind: CalcButtonKind.unaryFunction,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(
            button: button,
            isSecondary: true,
            isLongPress: true,
          ),
          controller,
        );

        expect(controller.calls, ['unary:1/x']);
      });

      test('🔥 Guard-тест: Secondary is ignored when not allowed', () async {
        final button = CalcButtonConfig(
          mainText: '÷',
          secondText: '1/x',
          mainKind: CalcButtonKind.operator,
          secondaryKind: CalcButtonKind.unaryFunction,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(
            button: button,
            isSecondary: false,
          ),
          controller,
        );

        expect(controller.calls, ['operator:÷']);
      });

      test('Secondary digit+unit is NOT allowed without Conv mode', () async {
        final button = CalcButtonConfig(
          mainText: '8',
          secondText: 'gallons',
          mainKind: CalcButtonKind.digit,
          secondaryKind: CalcButtonKind.unit,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(
            button: button,
            inputMode: InputMode.normal,
            isSecondary: true,
            isLongPress: true,
          ),
          controller,
        );

        // В normal режиме digit+unit не должен активироваться как secondary
        expect(controller.calls, ['digit:8']);
      });
    });

    group('Memory routing', () {
      test('Memory routes to handleMemory', () async {
        final button = CalcButtonConfig(
          mainText: 'M+',
          secondText: 'M-',
          mainKind: CalcButtonKind.memory,
          secondaryKind: CalcButtonKind.memory,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['memory:M+']);
      });
    });

    group('Special function routing', () {
      test('Special function routes to handleSpecialFunction', () async {
        final button = CalcButtonConfig(
          mainText: 'Angle',
          secondText: 'T.O. / ARC',
          mainKind: CalcButtonKind.specialFunction,
          secondaryKind: CalcButtonKind.specialFunction,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['special:Angle']);
      });
    });

    group('Clear routing', () {
      test('Clear routes to handleClear', () async {
        final button = CalcButtonConfig(
          mainText: 'Clear',
          secondText: '%',
          mainKind: CalcButtonKind.service,
          secondaryKind: CalcButtonKind.unaryFunction,
          style: CalcButtonsTable.defaultStyle,
        );

        await CalcButtonRouter.routeWithContext(
          ctx(button: button),
          controller,
        );

        expect(controller.calls, ['service:Clear']);
      });
    });

    group('🔥 Параметризованный тест: все кнопки роутятся правильно', () {
      test('All buttons route exactly one handler', () async {
        for (final button in CalcButtonsTable.all) {
          final testController = SpyCalcButtonController();

          await CalcButtonRouter.routeWithContext(
            ctx(button: button),
            testController,
          );

          expect(
            testController.calls.length,
            lessThanOrEqualTo(1),
            reason:
                'Кнопка "${button.mainText}" (mainKind=${button.mainKind}) '
                'должна вызывать максимум один handler, но вызвала: ${testController.calls}',
          );

          // mainKind всегда определён (required в конструкторе)
          expect(
            testController.calls,
            isNotEmpty,
            reason:
                'Кнопка "${button.mainText}" с mainKind=${button.mainKind} '
                'должна вызывать хотя бы один handler',
          );
        }
      });
    });

    group('🔥 Регрессионные тесты для известных багов', () {
      test('Скобки НЕ должны теряться (было: service → потеря)', () async {
        final openParen = CalcButtonsTable.findByMainText('(');
        final closeParen = CalcButtonsTable.findByMainText(')');

        expect(openParen, isNotNull, reason: 'Кнопка "(" должна существовать');
        expect(closeParen, isNotNull, reason: 'Кнопка ")" должна существовать');

        final openController = SpyCalcButtonController();
        await CalcButtonRouter.routeWithContext(
          ctx(button: openParen!),
          openController,
        );
        expect(openController.calls, ['operator:(']);

        final closeController = SpyCalcButtonController();
        await CalcButtonRouter.routeWithContext(
          ctx(button: closeParen!),
          closeController,
        );
        expect(closeController.calls, ['operator:)']);
      });

      test('Unit в Conv НЕ должен идти как digit (было: gallons → digit)', () async {
        final button = CalcButtonsTable.findByMainText('8');
        expect(button, isNotNull);
        expect(button!.secondaryKind, CalcButtonKind.unit);

        final controller = SpyCalcButtonController();
        await CalcButtonRouter.routeWithContext(
          ctx(
            button: button,
            inputMode: InputMode.unitConversion,
            isSecondary: false,
          ),
          controller,
        );

        // В Conv-режиме unit должен активироваться, а не digit
        expect(
          controller.calls.any((call) => call.startsWith('unit:')),
          true,
          reason: 'В Conv-режиме кнопка "8 | gallons" должна вызывать handleUnit, а не handleDigit',
        );
      });
    });
  });
}
