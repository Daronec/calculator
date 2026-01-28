import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conv_mode.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_result.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_result_display_helper.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_context.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/cut_calculator.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/angle_source.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/to_arc_calculator.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/to_arc_result.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/elbow_type.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_spec.dart' as engine;
import 'package:calc/features/calculator/domain/entities/pipe_spec.dart' as domain;

/// {@template pipe_functions_integration.class}
/// Интеграционный слой для Pipe-функций.
///
/// Содержит методы для обработки кнопок Travel, TO/ARC, CUT, Angle
/// с поддержкой ResultCycle и MeasurementInput.
/// {@endtemplate}
class PipeFunctionsIntegration {
  /// Обработка кнопки Travel (TRAV)
  ///
  /// [state] - состояние калькулятора
  ///
  /// Поведение:
  /// - Conv = ResultCycle → циклирование результатов
  /// - Без Conv → расчёт и создание цикла
  static void handleTravel(CalculatorState state) {
    // 1. Conv = ResultCycle → крутим цикл
    if (state.convMode.value == ConvMode.resultCycle) {
      final cycle = state.cycleRegistry.travelCycle;
      if (cycle == null || !cycle.hasNext) {
        return;
      }

      final next = cycle.next();
      _displayPipeResult(state, next);
      return;
    }

    // ❗ АКТИВАЦИЯ MeasurementInput для TRAV
    if (!state.measurementInput.isActive) {
      state.measurementInput.reset();
      // MeasurementInput активируется при первом вводе цифры
    }

    // 2. Без Conv → обычный расчёт
    final value = _getCurrentValue(state);
    if (value == null) {
      state.display.value = 'NO DATA';
      state.updateDisplay();
      return;
    }

    // ❗ РЕАЛЬНЫЙ РАСЧЁТ: Получаем PipeContext из pipeHandler
    final ctx = _calculateTravelContext(state, value);
    if (ctx == null) {
      state.display.value = 'NO DATA';
      state.updateDisplay();
      return;
    }

    state.cycleRegistry.createTravelCycle(ctx);
    final first = state.cycleRegistry.travelCycle!.current;
    _displayPipeResult(state, first);
  }

  /// Обработка кнопки T.O. / ARC
  ///
  /// [state] - состояние калькулятора
  static void handleToArc(CalculatorState state) {
    // 1. Conv = ResultCycle → крутим цикл
    if (state.convMode.value == ConvMode.resultCycle) {
      final cycle = state.cycleRegistry.toArcCycle;
      if (cycle == null || !cycle.hasNext) {
        return;
      }

      final next = cycle.next();
      _displayPipeResult(state, next);
      return;
    }

    // ❗ АКТИВАЦИЯ MeasurementInput для T.O. / ARC
    // Примечание: T.O. / ARC обычно не требует ввода значения,
    // но MeasurementInput может быть активирован для ввода угла
    if (!state.measurementInput.isActive) {
      state.measurementInput.reset();
      // MeasurementInput активируется при первом вводе цифры
    }

    // 2. Без Conv → расчёт TO/ARC
    // ❗ РЕАЛЬНЫЙ РАСЧЁТ: Получаем PipeContext из pipeHandler
    final ctx = _calculateToArcContext(state);
    if (ctx == null) {
      state.display.value = 'NO DATA';
      state.updateDisplay();
      return;
    }

    state.cycleRegistry.createToArcCycle(ctx);
    final first = state.cycleRegistry.toArcCycle!.current;
    _displayPipeResult(state, first);
  }

  /// Обработка кнопки CUT (Cutback)
  ///
  /// [state] - состояние калькулятора
  ///
  /// CUT не зависит от Conv и не цикличен.
  static void handleCut(CalculatorState state) {
    // ❗ РЕАЛЬНЫЙ РАСЧЁТ: Получаем данные из pipeHandler
    final travel = state.pipeFunctionsHandler.storedTravel;
    final gap = state.pipeFunctionsHandler.storedGap ?? 0.0;

    // Получаем TO из выражения (если есть) или из PipeContext
    double? takeOut;
    final takeOutFromExpression = state.getCurrentNumericInput();
    
    // Сначала пробуем получить TO из PipeContext (если есть)
    final pipeSpec = state.pipeFunctionsHandler.currentPipeSpec;
    final elbowTypeStr = state.pipeFunctionsHandler.currentElbowType;
    final angle = state.pipeFunctionsHandler.storedAngle;

    if (pipeSpec != null && elbowTypeStr != null && angle != null) {
      // Преобразуем String в ElbowType
      final elbowType = _parseElbowType(elbowTypeStr);
      if (elbowType != null) {
        // Конвертируем domain.PipeSpec в engine.PipeSpec
        final enginePipeSpec = _convertPipeSpec(pipeSpec);
        final toArc = ToArcCalculator.calculate(
          pipe: enginePipeSpec,
          elbowType: elbowType,
          angleDeg: angle,
        );
        takeOut = toArc.takeOutInch;
      }
    }

    // Если TO не вычислен из PipeContext, используем значение из выражения или storedCutback
    takeOut ??= takeOutFromExpression != 0.0 ? takeOutFromExpression : state.pipeFunctionsHandler.storedCutback;

    // Если значение из выражения отличается от сохраненного, обновляем сохраненное значение
    if (takeOut != null && takeOutFromExpression != 0.0 && takeOutFromExpression != state.pipeFunctionsHandler.storedCutback) {
      state.pipeFunctionsHandler.storedCutback = takeOutFromExpression;
    }

    // Если нет TRAV, показываем ошибку
    if (travel == null) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('Travel must be set before calculating Cutback');
      state.currentUnit.value = '';
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      return;
    }

    // Если нет TO, показываем ошибку
    if (takeOut == null) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('Take Out (TO) must be set before calculating Cutback');
      state.currentUnit.value = '';
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      return;
    }

    final cut = CutCalculator.calculate(
      travelInches: travel,
      takeOutInches: takeOut,
      gapInches: gap,
    );

    final formattedCut = state.formatResult(cut);
    final formattedTravel = state.formatResult(travel);
    final formattedTakeOut = state.formatResult(takeOut);
    final formattedGap = state.formatResult(gap);

    // Устанавливаем результат и очищаем выражение
    state.result.value = formattedCut;
    final currentUnitText =
        'CUT: $formattedCut" (TRAV: $formattedTravel", TO: $formattedTakeOut", GAP: $formattedGap")';
    state.currentUnit.value = currentUnitText;
    state.expression.value = '';
    state.isConversionMode.value = false;
    state.updateDisplay();
    
    debugPrint('handleCut: установлен result=${formattedCut}, currentUnit=$currentUnitText');
  }

  /// Обработка кнопки Angle / Slope
  ///
  /// [state] - состояние калькулятора
  static void handleAngle(CalculatorState state) {
    // 1. Conv = ResultCycle → циклирование отображения
    if (state.convMode.value == ConvMode.resultCycle) {
      state.angleFSM.nextMode();
      state.display.value = state.angleFSM.display();
      state.updateDisplay();
      return;
    }

    // 2. Ввод угла через MeasurementInput
    if (state.measurementInput.isActive) {
      final angle = state.measurementInput.finalize();
      state.angleFSM.setAngle(angle, AngleSource.manual);
      state.display.value = state.angleFSM.display();
      state.updateDisplay();
      return;
    }

    // 3. Повторное нажатие без Conv → просто показать
    state.display.value = state.angleFSM.display();
    state.updateDisplay();
  }

  /// Установка угла из Pipe-расчётов
  ///
  /// [state] - состояние калькулятора
  /// [angleDeg] - угол в градусах
  static void setAngleFromCalculation(CalculatorState state, double angleDeg) {
    state.angleFSM.setAngle(angleDeg, AngleSource.calculated);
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

  /// Вычислить PipeContext для Travel из текущих данных
  ///
  /// [state] - состояние калькулятора
  /// [travelValue] - значение Travel (если введено пользователем)
  ///
  /// Возвращает PipeContext или null, если недостаточно данных
  static PipeContext? _calculateTravelContext(
    CalculatorState state,
    double? travelValue,
  ) {
    final handler = state.pipeFunctionsHandler;
    final run = handler.storedRun;
    final offset = handler.storedOffset;
    final travel = travelValue ?? handler.storedTravel;

    double calculatedTravel;
    double calculatedAngle;

    // Если есть RUN и OFFSET, вычисляем TRAV и угол
    if (run != null && offset != null) {
      calculatedTravel = _calculateTravelFromRunOffset(run, offset);
      calculatedAngle = _calculateAngleFromRunOffset(run, offset);
    } else if (travel != null) {
      // Если есть только TRAV (введён пользователем)
      calculatedTravel = travel;
      calculatedAngle = handler.storedAngle ?? 0.0;
    } else {
      return null;
    }

    // Получаем TO/ARC если есть Pipe Spec и Elbow Type
    final domainPipeSpec = handler.currentPipeSpec;
    final elbowTypeStr = handler.currentElbowType;
    final elbowType = elbowTypeStr != null ? _parseElbowType(elbowTypeStr) : null;
    ToArcResult? toArc;
    engine.PipeSpec? enginePipeSpec;

    if (domainPipeSpec != null && elbowType != null) {
      // Конвертируем domain.PipeSpec в engine.PipeSpec
      enginePipeSpec = _convertPipeSpec(domainPipeSpec);
      toArc = ToArcCalculator.calculate(
        pipe: enginePipeSpec,
        elbowType: elbowType,
        angleDeg: calculatedAngle,
      );
    }

    return PipeContext(
      travelInches: calculatedTravel,
      angleDegrees: calculatedAngle,
      pipe: enginePipeSpec,
      elbowType: elbowType,
      toArc: toArc,
    );
  }

  /// Вычислить PipeContext для TO/ARC из текущих данных
  ///
  /// [state] - состояние калькулятора
  ///
  /// Возвращает PipeContext или null, если недостаточно данных
  static PipeContext? _calculateToArcContext(CalculatorState state) {
    final handler = state.pipeFunctionsHandler;
    final domainPipeSpec = handler.currentPipeSpec;
    final elbowTypeStr = handler.currentElbowType;
    final angle = handler.storedAngle;

    if (domainPipeSpec == null || elbowTypeStr == null || angle == null) {
      return null;
    }

    final elbowType = _parseElbowType(elbowTypeStr);
    if (elbowType == null) {
      return null;
    }

    // Конвертируем domain.PipeSpec в engine.PipeSpec
    final enginePipeSpec = _convertPipeSpec(domainPipeSpec);
    final toArc = ToArcCalculator.calculate(
      pipe: enginePipeSpec,
      elbowType: elbowType,
      angleDeg: angle,
    );

    return PipeContext(
      travelInches: handler.storedTravel ?? 0.0,
      angleDegrees: angle,
      pipe: enginePipeSpec,
      elbowType: elbowType,
      toArc: toArc,
    );
  }

  /// Вычислить Travel из Run и Offset
  ///
  /// Формула: TRAV = sqrt(RUN² + OFST²)
  static double _calculateTravelFromRunOffset(double run, double offset) {
    return math.sqrt(run * run + offset * offset);
  }

  /// Вычислить угол из Run и Offset
  ///
  /// Формула: angle = atan(OFST / RUN) × 180 / π
  static double _calculateAngleFromRunOffset(double run, double offset) {
    if (run == 0) return 0.0;
    return math.atan(offset / run) * 180 / math.pi;
  }

  /// Преобразовать строку в ElbowType
  ///
  /// [str] - строка типа отвода (LONG_RADIUS, SHORT_RADIUS, и т.д.)
  static ElbowType? _parseElbowType(String? str) {
    if (str == null) return null;
    final normalized = str.toUpperCase().replaceAll(' ', '_');
    switch (normalized) {
      case 'LONG_RADIUS':
      case 'LR':
        return ElbowType.longRadius;
      case 'SHORT_RADIUS':
      case 'SR':
        return ElbowType.shortRadius;
      case 'BUTT_WELD':
      case 'BW':
        return ElbowType.buttWeld;
      case 'FORGED':
      case 'FC':
        return ElbowType.forged;
      default:
        return null;
    }
  }

  /// Конвертировать domain.PipeSpec в engine.PipeSpec
  ///
  /// [domainSpec] - PipeSpec из domain layer
  ///
  /// Возвращает engine.PipeSpec
  static engine.PipeSpec _convertPipeSpec(domain.PipeSpec domainSpec) {
    return engine.PipeSpec(
      npsInch: domainSpec.nominalInch,
      odInch: domainSpec.odInch,
      idInch: domainSpec.idInch,
    );
  }
}
