import 'package:test/test.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/intent.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/wm_state.dart';
import 'package:calc/features/calculator/domain/audit/audit_event.dart';
import 'calculator_test_harness.dart';

/// Интеграционные тесты для базовой арифметики
/// 
/// Соответствуют разделу A из MANUAL_TESTING_GUIDE.md
/// 
/// Принцип: 1 manual scenario = 1 integration test
void main() {
  group('Integration: Basic Arithmetic (Section A)', () {
    test('A-1: 2 + 3 = 5', () {
      // Соответствует MANUAL_TESTING_GUIDE.md, Пример A-1
      final t = CalculatorTestHarness();

      // Шаги из мануала:
      // 1. Нажать [2]
      t.press(const Intent.digit('2'));
      
      // 2. Нажать [+]
      t.press(const Intent.addFunction('+'));
      
      // 3. Нажать [3]
      t.press(const Intent.digit('3'));
      
      // 4. Нажать [=]
      t.press(const Intent.equals());

      // Ожидаемый результат:
      // * Основной дисплей: 5
      // * Второстепенный дисплей: пусто
      expect(t.mainValue, equals(5.0),
          reason: 'Main display must show 5');
      expect(t.display.secondaryUpdateHistory.isEmpty, isTrue,
          reason: 'Secondary display must be empty');
      
      // Проверка FSM: состояние должно быть READY после расчета
      expect(t.currentState, equals(WMState.ready),
          reason: 'State must be READY after successful calculation');
      
      // Проверка контракта: EQUALS должен вызвать ровно один расчет
      expect(t.engine.calculateCalls, equals(1),
          reason: 'EQUALS must trigger exactly one calculation');
      
      // Проверка Audit Trail: должен быть записан Intent EQUALS
      final equalsEvents = t.audit.events
          .where((e) => e.type == AuditEventType.intent && e.name.contains('Equals'))
          .toList();
      expect(equalsEvents.length, greaterThan(0),
          reason: 'EQUALS intent must be recorded in audit trail');
      
      // Проверка Audit Trail: должен быть записан Effect CALCULATE
      final calculateEvents = t.audit.events
          .where((e) => e.type == AuditEventType.effectEmitted && e.name.contains('Calculate'))
          .toList();
      expect(calculateEvents.length, equals(1),
          reason: 'CALCULATE effect must be recorded exactly once');
    });

    test('A-2: 8 - 5 = 3', () {
      // Соответствует MANUAL_TESTING_GUIDE.md, Пример A-2
      final t = CalculatorTestHarness();

      t.press(const Intent.digit('8'));
      t.press(const Intent.addFunction('-'));
      t.press(const Intent.digit('5'));
      t.press(const Intent.equals());

      expect(t.mainValue, equals(3.0),
          reason: 'Main display must show 3');
      expect(t.display.errorUpdates, equals(0),
          reason: 'No error should be displayed');
    });

    test('A-3: 6 × 7 = 42', () {
      // Соответствует MANUAL_TESTING_GUIDE.md, Пример A-3
      final t = CalculatorTestHarness();

      t.press(const Intent.digit('6'));
      t.press(const Intent.addFunction('×'));
      t.press(const Intent.digit('7'));
      t.press(const Intent.equals());

      expect(t.mainValue, equals(42.0),
          reason: 'Main display must show 42');
    });

    test('A-4: 9 ÷ 3 = 3', () {
      // Соответствует MANUAL_TESTING_GUIDE.md, Пример A-4
      final t = CalculatorTestHarness();

      t.press(const Intent.digit('9'));
      t.press(const Intent.addFunction('÷'));
      t.press(const Intent.digit('3'));
      t.press(const Intent.equals());

      expect(t.mainValue, equals(3.0),
          reason: 'Main display must show 3');
    });

    test('A-5: Division by zero (error)', () {
      // Соответствует MANUAL_TESTING_GUIDE.md, Пример A-5
      final t = CalculatorTestHarness();

      t.press(const Intent.digit('5'));
      t.press(const Intent.addFunction('÷'));
      t.press(const Intent.digit('0'));
      t.press(const Intent.equals());

      // Ожидаемый результат:
      // * Основной дисплей: сообщение об ошибке
      // * Второстепенный дисплей: очищен
      expect(t.display.errorUpdates, equals(1),
          reason: 'Error must be shown');
      expect(t.display.errorHistory.isNotEmpty, isTrue,
          reason: 'Error message must be recorded');
      expect(t.display.clearSecondaryCalls, greaterThan(0),
          reason: 'Secondary display must be cleared on error');
      
      // Проверка FSM: состояние должно быть ERROR
      expect(t.currentState, equals(WMState.error),
          reason: 'State must be ERROR after calculation error');
    });

    test('A-6: (2 + 3) × 4 = 20', () {
      // Соответствует MANUAL_TESTING_GUIDE.md, Пример A-6
      final t = CalculatorTestHarness();

      t.press(const Intent.addFunction('('));
      t.press(const Intent.digit('2'));
      t.press(const Intent.addFunction('+'));
      t.press(const Intent.digit('3'));
      t.press(const Intent.addFunction(')'));
      t.press(const Intent.addFunction('×'));
      t.press(const Intent.digit('4'));
      t.press(const Intent.equals());

      expect(t.mainValue, equals(20.0),
          reason: 'Main display must show 20');
    });
  });
}

