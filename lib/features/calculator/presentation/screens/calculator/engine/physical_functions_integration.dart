import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conv_mode.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_result.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_result_display_helper.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/flow_cycle_factory.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/velocity_cycle_factory.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pressure_cycle_factory.dart';

/// {@template physical_functions_integration.class}
/// Интеграционный слой для физических функций (Flow, Velocity, Pressure).
///
/// Содержит методы для обработки кнопок Flow, Velocity, Pressure
/// с поддержкой ResultCycle и MeasurementInput.
/// {@endtemplate}
class PhysicalFunctionsIntegration {
  /// Обработка кнопки Flow
  ///
  /// [state] - состояние калькулятора
  ///
  /// Поведение:
  /// - Conv = ResultCycle → циклирование результатов
  /// - Без Conv → расчёт и создание цикла
  static void handleFlow(CalculatorState state) {
    // 1. Conv = ResultCycle → крутим цикл
    if (state.convMode.value == ConvMode.resultCycle) {
      final cycle = state.cycleRegistry.flowCycle;
      if (cycle == null || !cycle.hasNext) {
        return;
      }

      final next = cycle.next();
      _displayPipeResult(state, next);
      return;
    }

    // 2. Без Conv → обычный расчёт
    final value = _getCurrentValue(state);
    if (value == null) {
      state.display.value = 'NO DATA';
      state.updateDisplay();
      return;
    }

    // Создаём Flow Cycle
    final cycle = FlowCycleFactory.build(value);
    state.cycleRegistry.flowCycle = cycle;

    final first = cycle.current;
    _displayPipeResult(state, first);
  }

  /// Обработка кнопки Velocity
  ///
  /// [state] - состояние калькулятора
  static void handleVelocity(CalculatorState state) {
    // 1. Conv = ResultCycle → крутим цикл
    if (state.convMode.value == ConvMode.resultCycle) {
      final cycle = state.cycleRegistry.velocityCycle;
      if (cycle == null || !cycle.hasNext) {
        return;
      }

      final next = cycle.next();
      _displayPipeResult(state, next);
      return;
    }

    // 2. Без Conv → обычный расчёт
    final value = _getCurrentValue(state);
    if (value == null) {
      state.display.value = 'NO DATA';
      state.updateDisplay();
      return;
    }

    // Создаём Velocity Cycle
    final cycle = VelocityCycleFactory.build(value);
    state.cycleRegistry.velocityCycle = cycle;

    final first = cycle.current;
    _displayPipeResult(state, first);
  }

  /// Обработка кнопки Pressure
  ///
  /// [state] - состояние калькулятора
  static void handlePressure(CalculatorState state) {
    // 1. Conv = ResultCycle → крутим цикл
    if (state.convMode.value == ConvMode.resultCycle) {
      final cycle = state.cycleRegistry.pressureCycle;
      if (cycle == null || !cycle.hasNext) {
        return;
      }

      final next = cycle.next();
      _displayPipeResult(state, next);
      return;
    }

    // 2. Без Conv → обычный расчёт
    final value = _getCurrentValue(state);
    if (value == null) {
      state.display.value = 'NO DATA';
      state.updateDisplay();
      return;
    }

    // Создаём Pressure Cycle
    final cycle = PressureCycleFactory.build(value);
    state.cycleRegistry.pressureCycle = cycle;

    final first = cycle.current;
    _displayPipeResult(state, first);
  }

  /// Отображение PipeResult
  ///
  /// [state] - состояние калькулятора
  /// [result] - результат для отображения
  static void _displayPipeResult(CalculatorState state, PipeResult result) {
    final formatted = PipeResultDisplayHelper.format(
      result,
      resolution: state.measurementInput.resolution,
    );
    state.display.value = formatted;
    state.updateDisplay();
  }

  /// Получить текущее значение (из MeasurementInput или expression)
  ///
  /// [state] - состояние калькулятора
  static double? _getCurrentValue(CalculatorState state) {
    if (state.measurementInput.isActive) {
      return state.measurementInput.finalize();
    }

    try {
      return state.getCurrentNumericInput();
    } catch (e) {
      return null;
    }
  }
}
