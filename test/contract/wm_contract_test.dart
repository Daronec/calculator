import 'package:test/test.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/intent.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/effect.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/wm_state.dart';

/// Контрактные тесты для CalculatorWM
/// 
/// Эти тесты проверяют инварианты контракта WM, определенные в
/// contracts/calculator_wm.yaml.
/// 
/// См. contracts/calculator_wm.yaml для полного описания контракта.
void main() {
  group('CALCULATION_ONLY_AFTER_EQUALS', () {
    test('CALCULATE effect is emitted only after EQUALS intent', () {
      // Начинаем с IDLE
      var state = WMState.idle;
      
      // DIGIT не должен вызывать CALCULATE
      var result = WMFSM.transition(state, const Intent.digit('5'));
      expect(result.effects.any((e) => e is CalculateEffect), isFalse);
      state = result.newState;
      
      // Еще один DIGIT не должен вызывать CALCULATE
      result = WMFSM.transition(state, const Intent.digit('6'));
      expect(result.effects.any((e) => e is CalculateEffect), isFalse);
      state = result.newState;
      
      // Только EQUALS должен вызывать CALCULATE
      result = WMFSM.transition(state, const Intent.equals());
      expect(result.effects.any((e) => e is CalculateEffect), isTrue);
    });
  });

  group('ONE_CALCULATION_PER_EQUALS', () {
    test('each EQUALS intent produces exactly one CALCULATE effect', () {
      var state = WMState.editing;
      
      // Первый EQUALS
      var result = WMFSM.transition(state, const Intent.equals());
      var calculateEffects = result.effects.where((e) => e is CalculateEffect).toList();
      expect(calculateEffects.length, equals(1),
          reason: 'First EQUALS must produce exactly one CALCULATE effect');
      
      // Переходим в CALCULATING
      state = result.newState;
      expect(state, equals(WMState.calculating));
      
      // Второй EQUALS в CALCULATING не должен производить новый CALCULATE
      // (состояние CALCULATING блокирует новые расчеты)
      result = WMFSM.transition(state, const Intent.equals());
      calculateEffects = result.effects.where((e) => e is CalculateEffect).toList();
      expect(calculateEffects.length, equals(0),
          reason: 'EQUALS in CALCULATING state must not produce CALCULATE effect');
    });
  });

  group('NO_CALCULATION_WHEN_ERROR', () {
    test('EQUALS intent in ERROR state must not trigger calculation', () {
      var state = WMState.error;
      
      // EQUALS в состоянии ERROR не должен вызывать CALCULATE
      var result = WMFSM.transition(state, const Intent.equals());
      
      expect(result.effects.any((e) => e is CalculateEffect), isFalse,
          reason: 'EQUALS in ERROR state must not produce CALCULATE effect');
      expect(result.newState, equals(WMState.error),
          reason: 'State must remain ERROR');
    });
    
    test('ERROR state can be cleared with CLEAR intent', () {
      var state = WMState.error;
      
      // CLEAR должен перевести из ERROR в IDLE
      var result = WMFSM.transition(state, const Intent.clear());
      
      expect(result.newState, equals(WMState.idle),
          reason: 'CLEAR in ERROR state must transition to IDLE');
    });
  });

  group('FSM State Transitions', () {
    test('IDLE → DIGIT → EDITING', () {
      var state = WMState.idle;
      var result = WMFSM.transition(state, const Intent.digit('1'));
      expect(result.newState, equals(WMState.editing));
    });
    
    test('EDITING → EQUALS → CALCULATING', () {
      var state = WMState.editing;
      var result = WMFSM.transition(state, const Intent.equals());
      expect(result.newState, equals(WMState.calculating));
      expect(result.effects.any((e) => e is CalculateEffect), isTrue);
    });
    
    test('EDITING → CLEAR → IDLE', () {
      var state = WMState.editing;
      var result = WMFSM.transition(state, const Intent.clear());
      expect(result.newState, equals(WMState.idle));
    });
    
    test('READY → DIGIT → EDITING', () {
      var state = WMState.ready;
      var result = WMFSM.transition(state, const Intent.digit('1'));
      expect(result.newState, equals(WMState.editing));
    });
    
    test('ERROR → DIGIT → EDITING', () {
      var state = WMState.error;
      var result = WMFSM.transition(state, const Intent.digit('1'));
      expect(result.newState, equals(WMState.editing),
          reason: 'DIGIT in ERROR state must start new input');
    });
  });

  group('Golden Scenario Tests', () {
    test('DIGIT → DIGIT → EQUALS scenario', () {
      var state = WMState.idle;
      var allEffects = <Effect>[];
      
      // DIGIT 1
      var result = WMFSM.transition(state, const Intent.digit('1'));
      state = result.newState;
      allEffects.addAll(result.effects);
      
      // DIGIT 2
      result = WMFSM.transition(state, const Intent.digit('2'));
      state = result.newState;
      allEffects.addAll(result.effects);
      
      // EQUALS
      result = WMFSM.transition(state, const Intent.equals());
      state = result.newState;
      allEffects.addAll(result.effects);
      
      // Проверяем, что есть CALCULATE effect
      expect(allEffects.any((e) => e is CalculateEffect), isTrue,
          reason: 'EQUALS must produce CALCULATE effect');
      
      // Проверяем, что CALCULATE только один
      var calculateCount = allEffects.where((e) => e is CalculateEffect).length;
      expect(calculateCount, equals(1),
          reason: 'Must have exactly one CALCULATE effect');
    });
    
    test('ERROR → CLEAR → IDLE → DIGIT scenario', () {
      var state = WMState.error;
      
      // CLEAR
      var result = WMFSM.transition(state, const Intent.clear());
      state = result.newState;
      expect(state, equals(WMState.idle));
      
      // DIGIT
      result = WMFSM.transition(state, const Intent.digit('1'));
      state = result.newState;
      expect(state, equals(WMState.editing));
    });
  });

  group('INTENT_FIRST_API', () {
    test('all user actions must be converted to Intents', () {
      // Проверяем, что все основные действия имеют соответствующие Intent'ы
      expect(const Intent.digit('1'), isA<DigitIntent>());
      expect(const Intent.clear(), isA<ClearIntent>());
      expect(const Intent.equals(), isA<EqualsIntent>());
      expect(const Intent.delete(), isA<DeleteIntent>());
      expect(const Intent.changeMode(), isA<ChangeModeIntent>());
    });
  });
}

