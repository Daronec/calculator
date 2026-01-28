import 'package:test/test.dart';

import 'package:calc/features/calculator/domain/hydraulics/flow_regime.dart';
import 'package:calc/features/calculator/domain/hydraulics/flow_regime_resolver.dart';

/// Unit-тесты для FlowRegimeResolver
/// 
/// Проверяют корректное определение режима течения
/// на основе числа Рейнольдса.
void main() {
  group('FlowRegimeResolver', () {
    test('Flow regime is laminar for low Reynolds', () {
      expect(
        FlowRegimeResolver.resolve(1000),
        FlowRegime.laminar,
      );
    });

    test('Flow regime is laminar at threshold (Re = 2299)', () {
      expect(
        FlowRegimeResolver.resolve(2299),
        FlowRegime.laminar,
      );
    });

    test('Flow regime is turbulent at threshold (Re = 2300)', () {
      expect(
        FlowRegimeResolver.resolve(2300),
        FlowRegime.turbulent,
      );
    });

    test('Flow regime is turbulent for high Reynolds', () {
      expect(
        FlowRegimeResolver.resolve(10000),
        FlowRegime.turbulent,
      );
    });

    test('Flow regime is turbulent in transitional zone (Re = 3000)', () {
      // Transitional режим (2300 ≤ Re ≤ 4000) считается как turbulent
      expect(
        FlowRegimeResolver.resolve(3000),
        FlowRegime.turbulent,
      );
    });

    test('Flow regime is turbulent in transitional zone (Re = 4000)', () {
      expect(
        FlowRegimeResolver.resolve(4000),
        FlowRegime.turbulent,
      );
    });

    test('Flow regime is turbulent for very high Reynolds', () {
      expect(
        FlowRegimeResolver.resolve(100000),
        FlowRegime.turbulent,
      );
    });

    test('Flow regime is laminar for very low Reynolds', () {
      expect(
        FlowRegimeResolver.resolve(100),
        FlowRegime.laminar,
      );
    });

    test('Flow regime is laminar for Re = 0', () {
      expect(
        FlowRegimeResolver.resolve(0),
        FlowRegime.laminar,
      );
    });
  });
}
