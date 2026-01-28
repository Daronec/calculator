import 'effect.dart';
import 'intent.dart';

/// Состояние WM (FSM)
/// 
/// Формальная модель состояний для CalculatorWM.
/// 
/// См. contracts/calculator_wm.yaml для полного описания контракта.
enum WMState {
  /// Простой режим - калькулятор готов к вводу
  idle,
  
  /// Редактирование - пользователь вводит выражение
  editing,
  
  /// Готов - расчет выполнен, результат готов
  ready,
  
  /// Вычисление - расчет в процессе
  calculating,
  
  /// Ошибка - произошла ошибка расчета
  error,
}

/// Результат перехода FSM
class FSMTransitionResult {
  /// Новое состояние
  final WMState newState;
  
  /// Эффекты, которые должны быть эмитированы
  final List<Effect> effects;
  
  const FSMTransitionResult({
    required this.newState,
    required this.effects,
  });
}

/// FSM для CalculatorWM
/// 
/// Определяет формальные переходы состояний на основе Intent'ов.
class WMFSM {
  /// Выполнить переход из текущего состояния по Intent
  /// 
  /// Возвращает новое состояние и эффекты, которые должны быть эмитированы.
  static FSMTransitionResult transition(WMState currentState, Intent intent) {
    switch (currentState) {
      case WMState.idle:
        return _handleIdle(intent);
      
      case WMState.editing:
        return _handleEditing(intent);
      
      case WMState.ready:
        return _handleReady(intent);
      
      case WMState.calculating:
        return _handleCalculating(intent);
      
      case WMState.error:
        return _handleError(intent);
    }
  }
  
  static FSMTransitionResult _handleIdle(Intent intent) {
    switch (intent) {
      case DigitIntent():
        return FSMTransitionResult(
          newState: WMState.editing,
          effects: [const Effect.updateDisplay('')],
        );
      
      case ClearIntent():
        return const FSMTransitionResult(
          newState: WMState.idle,
          effects: [ClearDisplayEffect()],
        );
      
      default:
        // Неизвестный intent в IDLE - остаемся в IDLE
        return const FSMTransitionResult(
          newState: WMState.idle,
          effects: [],
        );
    }
  }
  
  static FSMTransitionResult _handleEditing(Intent intent) {
    switch (intent) {
      case DigitIntent():
        return const FSMTransitionResult(
          newState: WMState.editing,
          effects: [], // Display будет обновлен через другой механизм
        );
      
      case EqualsIntent():
        return const FSMTransitionResult(
          newState: WMState.calculating,
          effects: [CalculateEffect()],
        );
      
      case ClearIntent():
        return const FSMTransitionResult(
          newState: WMState.idle,
          effects: [ClearDisplayEffect()],
        );
      
      case DeleteIntent():
        return const FSMTransitionResult(
          newState: WMState.editing,
          effects: [], // Display будет обновлен через другой механизм
        );
      
      default:
        return const FSMTransitionResult(
          newState: WMState.editing,
          effects: [],
        );
    }
  }
  
  static FSMTransitionResult _handleReady(Intent intent) {
    switch (intent) {
      case DigitIntent():
        return FSMTransitionResult(
          newState: WMState.editing,
          effects: [const Effect.updateDisplay('')],
        );
      
      case EqualsIntent():
        // Повторный расчет с тем же выражением
        return const FSMTransitionResult(
          newState: WMState.calculating,
          effects: [CalculateEffect()],
        );
      
      case ClearIntent():
        return const FSMTransitionResult(
          newState: WMState.idle,
          effects: [ClearDisplayEffect()],
        );
      
      default:
        return const FSMTransitionResult(
          newState: WMState.ready,
          effects: [],
        );
    }
  }
  
  static FSMTransitionResult _handleCalculating(Intent intent) {
    // В состоянии CALCULATING большинство intent'ов игнорируются
    // Это состояние управляется асинхронным результатом расчета
    return const FSMTransitionResult(
      newState: WMState.calculating,
      effects: [],
    );
  }
  
  static FSMTransitionResult _handleError(Intent intent) {
    switch (intent) {
      case ClearIntent():
        return const FSMTransitionResult(
          newState: WMState.idle,
          effects: [ClearDisplayEffect()],
        );
      
      case DigitIntent():
        // Начало нового ввода после ошибки
        return FSMTransitionResult(
          newState: WMState.editing,
          effects: [const Effect.updateDisplay('')],
        );
      
      case EqualsIntent():
        // EQUALS в состоянии ERROR не должен вызывать расчет
        // Согласно контракту: NO_CALCULATION_WHEN_ERROR
        return const FSMTransitionResult(
          newState: WMState.error,
          effects: [],
        );
      
      default:
        return const FSMTransitionResult(
          newState: WMState.error,
          effects: [],
        );
    }
  }
}

