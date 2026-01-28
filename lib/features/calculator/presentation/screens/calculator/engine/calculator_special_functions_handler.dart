import 'dart:math' as math;

import 'package:calc/features/calculator/domain/entities/pipe_spec.dart';
import 'package:calc/features/calculator/domain/entities/properties_button_entity.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/pipe_functions_integration.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/physical_functions_integration.dart';
import 'package:calc/features/calculator/presentation/widgets/elbow_type_dialog.dart';
import 'package:calc/features/calculator/presentation/widgets/pipe_material_dialog.dart';
import 'package:calc/features/calculator/presentation/widgets/pipe_size_dialog.dart';
import 'package:calc/features/calculator/presentation/widgets/fittings_dialog.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

/// Обработчик специальных функций калькулятора
/// 
/// Обрабатывает все специальные функции, которые не обрабатываются другими обработчиками:
/// - Математические функции (sin, cos, tan, arcsin, arccos, arctan, sqrt, pow, x², 1/x, Xy, X 1/y)
/// - Гидравлические функции (Flow, Velocity, Area, Force)
/// - Геометрические функции (Circle, Pressure)
/// - Функции процента
/// - Angle/Slope (основная функция)
/// - Pipe Material, Pipe Size, Elbow Type (диалоги)
/// 
/// Примечание: Функции труб (Offset, Run, Travel, Roll, Cutback, Welder's Gap, T.O./Arc)
/// обрабатываются в CalculatorPipeFunctionsHandler.
/// Функции памяти (Store, Rcl, M+, M-, MC, Cost) обрабатываются в CalculatorMemoryHandler.
class CalculatorSpecialFunctionsHandler {
  /// Обработка нажатия кнопки специальной функции
  /// 
  /// Определяет тип функции и вызывает соответствующий обработчик.
  /// Возвращает true, если кнопка была обработана как специальная функция.
  /// 
  /// Примечание: Для диалогов (Pipe Material, Pipe Size, Elbow Type) метод асинхронный.
  Future<bool> handleButton(PropertiesButtonEntity button, CalculatorState state) async {
    final mainText = button.mainText;
    final secondText = button.secondText;
    final isConversionMode = state.isConversionMode.value;

    // ❗ НОВАЯ АРХИТЕКТУРА: Проверяем, является ли кнопка Pipe-кнопкой
    // Если да → сбрасываем режим дроби перед обработкой
    final isPipeButton = mainText == 'Offset' || mainText == 'Run' || mainText == 'Travel' ||
        mainText == 'T.O./Arc' || mainText == 'Angle/Slope' || secondText == 'Cutback' ||
        secondText == 'Cut' || secondText == "Welder's Gap" || secondText == 'Welder`s Gap';
    
    if (isPipeButton) {
      state.resetFractionMode();
    }

    // В режиме конвертации используем secondText вместо mainText для функций
    final effectiveMainText = isConversionMode &&
            secondText.isNotEmpty &&
            secondText != ' '
        ? secondText
        : mainText;
    final effectiveSecondText = isConversionMode &&
            secondText.isNotEmpty &&
            secondText != ' '
        ? mainText
        : secondText;

    debugPrint(
      '_handleSpecialFunction: mainText=$mainText, secondText=$secondText, isConversionMode=$isConversionMode',
    );
    debugPrint(
      '_handleSpecialFunction: effectiveMainText=$effectiveMainText, effectiveSecondText=$effectiveSecondText',
    );

    // Обработка функций труб (Pipe Material, Pipe Size, Elbow Type)
    // ВАЖНО: Проверяем Pipe Material ПЕРЕД Elbow Type, так как Elbow Type - это второстепенная функция
    final isPipeMaterial = effectiveMainText == 'Pipe Material' ||
        effectiveSecondText == 'Pipe Material' ||
        effectiveMainText == 'Pipe Mat`l' ||
        effectiveSecondText == 'Pipe Mat`l' ||
        mainText == 'Pipe Material' ||
        secondText == 'Pipe Material' ||
        mainText == 'Pipe Mat`l' ||
        secondText == 'Pipe Mat`l';

    // Проверяем функцию Elbow Type (второстепенная функция кнопки Pipe Mat`l)
    // Elbow Type активируется только в режиме конвертации (Conv + Pipe Mat`l)
    final isElbowType = isConversionMode &&
        (effectiveMainText == 'Elbow Type' ||
            effectiveSecondText == 'Elbow Type' ||
            mainText == 'Elbow Type' ||
            secondText == 'Elbow Type');

    // Сначала проверяем Pipe Material (основная функция)
    if (isPipeMaterial && !isElbowType) {
      debugPrint(
        'Обработка Pipe Material: mainText=$mainText, effectiveMainText=$effectiveMainText',
      );
      return await handlePipeMaterial(state);
    }

    // Затем проверяем Elbow Type (второстепенная функция, только в режиме конвертации)
    if (isElbowType) {
      debugPrint(
        'Обработка Elbow Type: mainText=$mainText, effectiveMainText=$effectiveMainText',
      );
      return await handleElbowType(state);
    }

    if (effectiveMainText == 'Pipe Size' ||
        effectiveSecondText == 'Pipe Size' ||
        mainText == 'Pipe Size' ||
        secondText == 'Pipe Size') {
      return await handlePipeSize(state);
    }

    // Обработка функции T.O./Arc (второстепенная функция кнопки Angle/Slope)
    // T.O./Arc активируется только в режиме конвертации (Conv + Angle/Slope)
    final isToArc = isConversionMode &&
        (effectiveMainText == 'T.O./Arc' ||
            effectiveSecondText == 'T.O./Arc' ||
            mainText == 'T.O./Arc' ||
            secondText == 'T.O./Arc');

    if (isToArc) {
      debugPrint(
        'Обработка T.O./Arc: mainText=$mainText, effectiveMainText=$effectiveMainText',
      );
      // ❗ НОВАЯ ЛОГИКА: Используем PipeFunctionsIntegration
      PipeFunctionsIntegration.handleToArc(state);
      return true;
    }

    // Обработка функции Angle/Slope (основная функция)
    if ((effectiveMainText == 'Angle/Slope' ||
            effectiveSecondText == 'Angle/Slope' ||
            mainText == 'Angle/Slope' ||
            secondText == 'Angle/Slope') &&
        !isConversionMode) {
      // ❗ НОВАЯ ЛОГИКА: Используем PipeFunctionsIntegration
      PipeFunctionsIntegration.handleAngle(state);
      return true;
    }

    // Обработка функции Circle (перед другими функциями)
    if (mainText == 'Circle' || secondText == 'Circle') {
      // В режиме конвертации: Conv + Circle = Pressure
      if (isConversionMode && secondText == 'Pressure') {
        // ❗ НОВАЯ ЛОГИКА: Используем PhysicalFunctionsIntegration
        PhysicalFunctionsIntegration.handlePressure(state);
        return true;
      }
      // Обычный режим: Circle - вычисление площади круга и длины окружности
      if (!isConversionMode) {
        return handleCircle(state);
      }
    }

    // Обработка функции Flow (Conv + ()
    if (mainText == '(' && isConversionMode && secondText == 'Flow') {
      // ❗ НОВАЯ ЛОГИКА: Используем PhysicalFunctionsIntegration
      PhysicalFunctionsIntegration.handleFlow(state);
      return true;
    }

    // Обработка функции Velocity (Conv + ))
    if (mainText == ')' && isConversionMode && secondText == 'Velocity') {
      // ❗ НОВАЯ ЛОГИКА: Используем PhysicalFunctionsIntegration
      PhysicalFunctionsIntegration.handleVelocity(state);
      return true;
    }

    // Обработка функции Процент (Conv + Clear)
    if (mainText == 'Clear' && isConversionMode && secondText == '%') {
      return handlePercent(state);
    }

    // Обработка функции Area (Conv + √x)
    if (isConversionMode &&
        (effectiveMainText == 'Area' ||
            effectiveSecondText == 'Area' ||
            effectiveMainText.toLowerCase() == 'area' ||
            effectiveSecondText.toLowerCase() == 'area')) {
      return handleArea(state);
    }

    // Обработка функции Force (Conv + х²)
    if (isConversionMode &&
        (effectiveMainText == 'Force' ||
            effectiveSecondText == 'Force' ||
            effectiveMainText.toLowerCase() == 'force' ||
            effectiveSecondText.toLowerCase() == 'force')) {
      return handleForce(state);
    }

    // Обработка функций труб (Offset, Run, Travel)
    // Проверяем ПЕРЕД второстепенными функциями (Cutback, Welder's Gap, Roll)
    if (effectiveMainText == 'Offset' ||
        effectiveSecondText == 'Offset' ||
        mainText == 'Offset' ||
        secondText == 'Offset') {
      // Проверяем, не является ли это Welder's Gap (Conv + Offset)
      if (isConversionMode && (secondText == "Welder's Gap" || secondText == 'Welder`s Gap')) {
        return handleWeldersGap(state);
      }
      // Обычная функция Offset
      if (!isConversionMode) {
        return handleOffset(state);
      }
    }

    if (effectiveMainText == 'Run' ||
        effectiveSecondText == 'Run' ||
        mainText == 'Run' ||
        secondText == 'Run') {
      // Проверяем, не является ли это Cutback (Conv + Run)
      if (isConversionMode && (secondText == 'Cutback' || secondText == 'Cut')) {
        // ❗ НОВАЯ ЛОГИКА: Используем PipeFunctionsIntegration
        PipeFunctionsIntegration.handleCut(state);
        return true;
      }
      // Обычная функция Run
      if (!isConversionMode) {
        return handleRun(state);
      }
    }

    if (effectiveMainText == 'Travel' ||
        effectiveSecondText == 'Travel' ||
        mainText == 'Travel' ||
        secondText == 'Travel') {
      // Проверяем, не является ли это Roll (Conv + Travel)
      if (isConversionMode && (secondText == 'Roll' || effectiveSecondText == 'Roll')) {
        return handleRoll(state);
      }
      // ❗ НОВАЯ ЛОГИКА: Всегда используем PipeFunctionsIntegration для поддержки resultCycle
      PipeFunctionsIntegration.handleTravel(state);
      return true;
    }

    // Обработка функции DMS ↔ DEG (Conv + .)
    if (mainText == '.' && isConversionMode &&
        (secondText == 'dms←→deg' ||
            secondText.contains('dms') ||
            secondText.contains('deg'))) {
      return handleDmsDegConversion(state);
    }

    // Нормализуем названия функций (приводим к нижнему регистру для сравнения)
    final normalizedMainText = effectiveMainText.toLowerCase();
    final normalizedSecondText = effectiveSecondText.toLowerCase();

    // Получаем значение для вычисления (из выражения или результата)
    // Используем getCurrentNumericInput(), который правильно очищает значение от символов градусов, ошибок и кавычек
    double valueToCalculate;
    try {
      valueToCalculate = state.getCurrentNumericInput();
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.updateDisplay();
      return false;
    }

    // Обработка обратных тригонометрических функций (проверяем ПЕРЕД прямыми функциями)
    if (normalizedMainText == 'arcsine' || normalizedMainText == 'arcsin') {
      final calculatedValue = state.functionsService.asin(valueToCalculate);
      state.result.value = '${state.formatResult(calculatedValue)}°';
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    if (normalizedMainText == 'arccos' || normalizedMainText == 'arccosine') {
      final calculatedValue = state.functionsService.acos(valueToCalculate);
      state.result.value = '${state.formatResult(calculatedValue)}°';
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    if (normalizedMainText == 'arctan' || normalizedMainText == 'arctangent') {
      final calculatedValue = state.functionsService.atan(valueToCalculate);
      debugPrint('ArcTan: calculatedValue=$calculatedValue');
      state.result.value = '${state.formatResult(calculatedValue)}°';
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    // Обработка тригонометрических функций (проверяем ПОСЛЕ обратных функций)
    if (normalizedMainText == 'sine' || normalizedMainText == 'sin') {
      final calculatedValue = state.functionsService.sin(valueToCalculate);
      state.result.value = state.formatResult(calculatedValue);
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    if (normalizedMainText == 'cos') {
      final calculatedValue = state.functionsService.cos(valueToCalculate);
      state.result.value = state.formatResult(calculatedValue);
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    if (normalizedMainText == 'tan') {
      final calculatedValue = state.functionsService.tan(valueToCalculate);
      state.result.value = state.formatResult(calculatedValue);
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    // Обработка квадратного корня
    if (normalizedMainText == '√x' ||
        normalizedSecondText == '√x' ||
        normalizedMainText == 'sqrt' ||
        normalizedSecondText == 'sqrt') {
      try {
        final calculatedValue = state.functionsService.sqrt(valueToCalculate);
        state.result.value = state.formatResult(calculatedValue);
        state.expression.value = '';
        state.updateDisplay();
        return true;
      } catch (e) {
        state.result.value = state.l10n?.calculatorError ?? 'Ошибка';
        state.setError(state.l10n?.squareRootOfNegativeError ?? 'Квадратный корень из отрицательного числа');
        state.expression.value = '';
        state.updateDisplay();
        debugPrint('Ошибка вычисления √x: $e');
        return true;
      }
    }

    // Обработка обратного значения (1/x)
    // Функция 1/x должна обрабатываться только в режиме конвертации (Conv + ÷)
    // или когда mainText/effectiveMainText явно равен '1/x'
    // ВАЖНО: Не обрабатываем 1/x, если mainText == '÷' и мы НЕ в режиме конвертации
    // (в этом случае это оператор деления, а не функция 1/x)
    final shouldHandleReciprocal = (isConversionMode && mainText == '÷' && secondText == '1/x') ||
        (normalizedMainText == '1/x' && mainText != '÷' && !isConversionMode) ||
        (normalizedMainText == 'reciprocal' && mainText != '÷') ||
        (normalizedSecondText == 'reciprocal' && mainText != '÷');
    
    debugPrint(
      'Обработка 1/x: mainText="$mainText", secondText="$secondText", '
      'isConversionMode=$isConversionMode, normalizedMainText="$normalizedMainText", '
      'shouldHandleReciprocal=$shouldHandleReciprocal',
    );
    
    if (shouldHandleReciprocal) {
      try {
        final calculatedValue = state.functionsService.reciprocal(valueToCalculate);
        state.result.value = state.formatResult(calculatedValue);
        state.expression.value = '';
        state.updateDisplay();
        debugPrint('1/x: вычислено значение $calculatedValue');
        return true;
      } catch (e) {
        // Обработка ошибки деления на ноль
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.setError(state.l10n?.divisionByZeroError ?? 'Деление на ноль');
        state.expression.value = '';
        state.updateDisplay();
        debugPrint('Ошибка вычисления 1/x: $e');
        return true;
      }
    }

    // Обработка квадрата числа (X2, х²)
    if (normalizedMainText == 'x2' ||
        normalizedSecondText == 'x2' ||
        normalizedMainText == 'х²' ||
        normalizedSecondText == 'х²' ||
        normalizedMainText == 'x²' ||
        normalizedSecondText == 'x²' ||
        mainText == 'X2' ||
        secondText == 'X2') {
      final calculatedValue = state.functionsService.pow(valueToCalculate, 2);
      state.result.value = state.formatResult(calculatedValue);
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    // Обработка степени (Xy, xʸ)
    if (normalizedMainText == 'xy' ||
        normalizedSecondText == 'xy' ||
        mainText == 'Xy' ||
        secondText == 'Xy' ||
        mainText == 'xʸ' ||
        secondText == 'xʸ' ||
        mainText == 'x^y' ||
        secondText == 'x^y') {
      // Добавляем символ степени в выражение
      state.expressionService.addCharacter('^');
      state.expression.value = state.expressionService.currentExpression;
      state.updateDisplay();
      return true;
    }

    // Обработка корня степени (X 1/y)
    if (normalizedMainText == 'x 1/y' ||
        normalizedSecondText == 'x 1/y' ||
        mainText == 'X 1/y' ||
        secondText == 'X 1/y') {
      // Добавляем корень степени в выражение
      state.expressionService.addCharacter('^(1/');
      state.expression.value = state.expressionService.currentExpression;
      state.updateDisplay();
      return true;
    }

    return false;
  }

  /// Обработка функции Circle
  bool handleCircle(CalculatorState state) {
    try {
      final diameter = state.getCurrentNumericInput();
      final radius = diameter / 2.0;

      // Вычисляем площадь круга: π × r²
      final area = state.functionsService.circleArea(radius);

      // Вычисляем длину окружности: π × d
      final circumference =
          state.functionsService.circleCircumference(radius * 2.0);

      final formattedArea = state.formatResult(area);
      final formattedCircumference = state.formatResult(circumference);

      state.result.value = formattedArea;
      state.currentUnit.value =
          'Area: $formattedArea, Circumference: $formattedCircumference';
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.clearExpression();
      state.updateDisplay();

      debugPrint(
        'Circle: диаметр $diameter, площадь: $formattedArea, окружность: $formattedCircumference',
      );
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorCircleCalculation ?? 'Error calculating Circle'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления Circle: $e');
      return true;
    }
  }

  /// Обработка функции Pressure
  bool handlePressure(CalculatorState state) {
    try {
      final value = state.getCurrentNumericInput();

      // Конвертация между единицами давления
      // Предполагаем, что введенное значение в PSI
      final pressurePsi = value; // фунты на квадратный дюйм
      final pressureKpa = value * 6.89476; // килопаскали (1 PSI = 6.89476 KPa)
      final pressureBar = value * 0.0689476; // бары (1 PSI = 0.0689476 Bar)

      final formattedPsi = state.formatResult(pressurePsi);
      final formattedKpa = state.formatResult(pressureKpa);
      final formattedBar = state.formatResult(pressureBar);

      state.result.value = formattedPsi;
      state.currentUnit.value =
          'PSI: $formattedPsi, KPa: $formattedKpa, Bar: $formattedBar';
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.clearExpression();
      state.updateDisplay();

      debugPrint(
        'Pressure: значение $value PSI, KPa: $formattedKpa, Bar: $formattedBar',
      );
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorPressureCalculation ?? 'Error calculating Pressure'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления Pressure: $e');
      return true;
    }
  }

  /// Обработка функции Force
  bool handleForce(CalculatorState state) {
    try {
      final value = state.getCurrentNumericInput();

      // Конвертируем между фунт-силой (LBF) и Ньютонами (N)
      // Определяем единицу по значению: используем коэффициент конвертации для определения
      // наиболее вероятной единицы измерения
      // 1 LBF = 4.44822 N
      // 
      // Логика определения:
      // - Если значение * 4.44822 дает "разумное" число (< 1000), скорее всего это LBF
      // - Если значение / 4.44822 дает "разумное" число (< 100), скорее всего это N
      // - Порог ~100 выбран потому что типичные значения: LBF (1-100), N (50-500)
      const double lbfToN = 4.44822;
      final double valueAsN = value * lbfToN;
      final double valueAsLbf = value / lbfToN;
      
      // Определяем, какая единица более вероятна
      // Если значение в LBF даст разумное число в N (< 1000), и значение в N даст большое число в LBF (> 100),
      // то скорее всего это LBF
      final bool isInputInNewtons = valueAsN > 1000 || valueAsLbf < 1;

      final double forceLbf;
      final double forceN;
      final String formattedLbf;
      final String formattedN;
      final String resultValue;
      final String currentUnitText;

      if (isInputInNewtons) {
        // Введенное значение в N, конвертируем в LBF
        forceN = value;
        forceLbf = forceN / lbfToN;
        formattedLbf = state.formatResult(forceLbf);
        formattedN = state.formatResult(forceN);
        resultValue = formattedLbf;
        currentUnitText = 'Force: $formattedLbf LBF ($formattedN N)';
      } else {
        // Введенное значение в LBF, конвертируем в N
        forceLbf = value;
        forceN = forceLbf * lbfToN;
        formattedLbf = state.formatResult(forceLbf);
        formattedN = state.formatResult(forceN);
        resultValue = formattedN;
        currentUnitText = 'Force: $formattedN N ($formattedLbf LBF)';
      }

      state.result.value = resultValue;
      state.currentUnit.value = currentUnitText;
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.clearExpression();
      state.updateDisplay();

      debugPrint('Force: значение $value, LBF: $formattedLbf, N: $formattedN');
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorForceCalculation ?? 'Error calculating Force'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления Force: $e');
      return true;
    }
  }

  /// Обработка функции Area
  bool handleArea(CalculatorState state) {
    try {
      // Проверяем, есть ли данные о трубе (ID) из Pipe Size
      final pipeSpec = state.pipeFunctionsHandler.currentPipeSpec;

      if (pipeSpec != null) {
        // Есть данные о трубе - используем площадь из базы данных
        final areaSqInch = pipeSpec.areaSqInch;
        final formattedArea = state.formatResult(areaSqInch);
        final formattedId = state.formatResult(pipeSpec.idInch);

        state.result.value = formattedArea;
        state.currentUnit.value = 'Area: $formattedArea in² (ID: $formattedId")';
        state.expression.value = '';
        state.isConversionMode.value = false;
        state.clearExpression();
        state.updateDisplay();

        debugPrint(
          'Area: площадь из базы данных для ID $formattedId" = $formattedArea in²',
        );
        return true;
      } else {
        // Нет данных о трубе - вычисляем площадь из введенного диаметра
        final diameter = state.getCurrentNumericInput();

        if (diameter <= 0) {
          state.setError('Диаметр должен быть положительным числом');
          state.result.value = state.l10n?.calculatorError ?? 'Error';
          state.currentUnit.value = '';
          state.isConversionMode.value = false;
          state.updateDisplay();
          return true;
        }

        // Вычисляем площадь: A = π * (ID/2)²
        final areaSqInch = state.hydraulicsService.areaFromId(diameter);
        final formattedArea = state.formatResult(areaSqInch);
        final formattedDiameter = state.formatResult(diameter);

        state.result.value = formattedArea;
        state.currentUnit.value =
            'Area: $formattedArea in² (ID: $formattedDiameter")';
        state.expression.value = '';
        state.isConversionMode.value = false;
        state.clearExpression();
        state.updateDisplay();

        debugPrint('Area: диаметр $formattedDiameter", площадь: $formattedArea in²');
        return true;
      }
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorAreaCalculation ?? 'Error calculating Area'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления Area: $e');
      return true;
    }
  }

  /// Обработка функции Flow
  bool handleFlow(CalculatorState state) {
    try {
      final value = state.getCurrentNumericInput();

      // Проверяем, есть ли данные о трубе (ID) из Pipe Size
      final pipeId = state.pipeFunctionsHandler.currentPipeSpec?.idInch;

      if (pipeId != null && pipeId > 0) {
        // Есть данные о трубе - вычисляем расход из скорости (FPS)
        // Предполагаем, что введенное значение - это скорость в FPS
        final velocityFps = value;
        final gpm = state.hydraulicsService.gpmFromVelocity(
          velocityFps: velocityFps,
          idInch: pipeId,
        );

        final formattedGpm = state.formatResult(gpm);
        final formattedVelocity = state.formatResult(velocityFps);

        state.result.value = formattedGpm;
        state.currentUnit.value =
            'GPM: $formattedGpm (FPS: $formattedVelocity, ID: ${state.formatResult(pipeId)}")';
        state.expression.value = '';
        state.isConversionMode.value = false;
        state.clearExpression();
        state.updateDisplay();

        debugPrint(
          'Flow: скорость $velocityFps FPS, диаметр $pipeId", расход: $formattedGpm GPM',
        );
        return true;
      } else {
        // Нет данных о трубе - просто устанавливаем расход
        // Предполагаем, что введенное значение - это расход в GPM
        final gpm = value;
        final formattedGpm = state.formatResult(gpm);

        state.result.value = formattedGpm;
        state.currentUnit.value = 'GPM: $formattedGpm';
        state.expression.value = '';
        state.isConversionMode.value = false;
        state.clearExpression();
        state.updateDisplay();

        debugPrint(
          'Flow: расход $formattedGpm GPM (требуется Pipe Size для расчета из скорости)',
        );
        return true;
      }
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorFlowCalculation ?? 'Error calculating Flow'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления Flow: $e');
      return true;
    }
  }

  /// Обработка функции Velocity
  bool handleVelocity(CalculatorState state) {
    try {
      final value = state.getCurrentNumericInput();

      // Проверяем, есть ли данные о трубе (ID) из Pipe Size
      final pipeId = state.pipeFunctionsHandler.currentPipeSpec?.idInch;

      if (pipeId != null && pipeId > 0) {
        // Есть данные о трубе - вычисляем скорость из расхода (GPM)
        // Предполагаем, что введенное значение - это расход в GPM
        final gpm = value;
        final velocityFps = state.hydraulicsService.velocityFromGpm(
          gpm: gpm,
          idInch: pipeId,
        );

        final formattedVelocity = state.formatResult(velocityFps);
        final formattedGpm = state.formatResult(gpm);

        state.result.value = formattedVelocity;
        state.currentUnit.value =
            'FPS: $formattedVelocity (GPM: $formattedGpm, ID: ${state.formatResult(pipeId)}")';
        state.expression.value = '';
        state.isConversionMode.value = false;
        state.clearExpression();
        state.updateDisplay();

        debugPrint(
          'Velocity: расход $gpm GPM, диаметр $pipeId", скорость: $formattedVelocity FPS',
        );
        return true;
      } else {
        // Нет данных о трубе - показываем ошибку
        state.clearExpression();
        state.result.value = 'Ошибка';
        state.setError('Сначала выберите материал и размер трубы');
        state.currentUnit.value = '';
        state.isConversionMode.value = false;
        state.updateDisplay();

        debugPrint(
          'Velocity: ошибка - требуется Pipe Size для расчета скорости из расхода',
        );
        return true;
      }
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorVelocityCalculation ?? 'Error calculating Velocity'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления Velocity: $e');
      return true;
    }
  }

  /// Обработка функции Angle/Slope
  bool handleAngleSlope(CalculatorState state) {
    try {
      final value = state.getCurrentNumericInput();
      // Если значение в разумном диапазоне, считаем его углом
      if (value >= 0 && value <= 90) {
        final formattedAngle = state.formatResult(value);
        state.result.value = formattedAngle;
        state.currentUnit.value = 'Angle: $formattedAngle°';
        state.expression.value = '';
        state.isConversionMode.value = false;
        state.clearExpression();
        state.updateDisplay();
        debugPrint('Angle/Slope: установлен угол $formattedAngle°');
        return true;
      } else {
        state.setError('Угол должен быть в диапазоне 0-90°');
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }
    } catch (e) {
      state.setError('${state.l10n?.errorAngleCalculation ?? 'Error calculating angle'}: $e');
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.currentUnit.value = '';
      state.updateDisplay();
      debugPrint('Ошибка вычисления угла: $e');
      return true;
    }
  }

  /// Обработка функции T.O./Arc
  /// 
  /// Вычисляет длины дуг отвода трубы (IARC, CARC, OARC) и TO (Take Out).
  /// Использует сохраненный угол из Offset/Run или введенный вручную.
  bool handleToArc(CalculatorState state) {
    try {
      // Получаем угол из текущего значения (или используем 90° по умолчанию)
      double angleDegrees = 90.0; // Угол по умолчанию для стандартных отводов

      // Приоритет 1: Используем сохраненный угол из Offset/Run (если есть)
      if (state.pipeFunctionsHandler.storedAngle != null) {
        angleDegrees = state.pipeFunctionsHandler.storedAngle!;
        debugPrint(
          'T.O./Arc: используем сохраненный угол из Offset/Run: $angleDegrees°',
        );
      }
      // Приоритет 2: Извлекаем угол из currentUnit.value (формат "Angle: XX°")
      else if (state.currentUnit.value.isNotEmpty &&
          state.currentUnit.value.contains('Angle:')) {
        try {
          final angleMatch =
              RegExp(r'Angle:\s*([\d.]+)°').firstMatch(state.currentUnit.value);
          if (angleMatch != null) {
            angleDegrees = double.parse(angleMatch.group(1)!);
            debugPrint('T.O./Arc: извлечен угол из currentUnit: $angleDegrees°');
          }
        } catch (e) {
          debugPrint('Ошибка извлечения угла из currentUnit: $e');
        }
      }
      // Приоритет 3: Используем значение из выражения (если введено вручную)
      else if (state.expression.value.isNotEmpty) {
        angleDegrees = state.getCurrentNumericInput();
        debugPrint('T.O./Arc: используем угол из выражения: $angleDegrees°');
      }
      // Приоритет 4: Пытаемся получить угол из result.value (если это число в диапазоне углов)
      else {
        final resultValue = state.result.value
            .replaceAll('"', '')
            .replaceAll('°', '')
            .replaceAll(state.l10n?.calculatorError ?? 'Error', '')
            .trim();
        if (resultValue.isNotEmpty) {
          try {
            final parsedValue = double.parse(resultValue);
            // Если значение в разумном диапазоне углов (больше 0 и до 90), используем его
            // Угол не может быть 0 для отвода, поэтому проверяем > 0
            // Значения больше 90 обычно не используются для стандартных отводов
            if (parsedValue > 0 && parsedValue <= 90) {
              angleDegrees = parsedValue;
              debugPrint('T.O./Arc: используем угол из result.value: $angleDegrees°');
            } else {
              debugPrint(
                'T.O./Arc: значение из result.value ($parsedValue) не похоже на угол (должно быть > 0 и <= 90), используем 90° по умолчанию',
              );
            }
          } catch (e) {
            // Если не удалось распарсить, используем 90° по умолчанию
            debugPrint(
              'Не удалось распарсить угол из $resultValue, используем 90° по умолчанию',
            );
          }
        } else {
          debugPrint('T.O./Arc: нет данных об угле, используем 90° по умолчанию');
        }
      }

      // Проверяем диапазон угла
      if (angleDegrees < 0 || angleDegrees > 360) {
        state.setError('Угол должен быть в диапазоне 0-360°');
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }

      // Получаем радиусы фитинга из базы данных
      final pipeMaterial = state.pipeFunctionsHandler.currentPipeMaterial;
      final pipeSize = state.pipeFunctionsHandler.currentPipeSize;
      final elbowType = state.pipeFunctionsHandler.currentElbowType;

      if (pipeMaterial == null || pipeSize == null || elbowType == null) {
        state.setError('Сначала выберите материал трубы, размер и тип отвода');
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }

      // Преобразуем тип отвода в формат базы данных
      String elbowTypeKey;
      if (elbowType == 'LONG_RADIUS' || elbowType == 'Long Radius (LR)') {
        elbowTypeKey = 'LONG_RADIUS';
      } else if (elbowType == 'SHORT_RADIUS' ||
          elbowType == 'Short Radius (SR)') {
        elbowTypeKey = 'SHORT_RADIUS';
      } else {
        state.setError('Неизвестный тип отвода: $elbowType');
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }

      // Получаем OD трубы для вычисления inner/outer радиусов
      final pipeSpec = state.pipeFunctionsHandler.currentPipeSpec;
      if (pipeSpec == null) {
        state.setError('Сначала выберите размер трубы (Pipe Size)');
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }

      // Получаем CLR (centerRadius) из базы данных
      final fittingRadius = state.fittingRadiiService.lookupFittingRadius(
        material: pipeMaterial,
        elbowType: elbowTypeKey,
        pipeSize: pipeSize,
      );

      if (fittingRadius == null) {
        state.setError(
          'Радиусы фитинга не найдены для материала $pipeMaterial, размера $pipeSize", типа $elbowTypeKey',
        );
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }

      // Вычисляем inner и outer радиусы на основе CLR и OD
      final innerRadius = fittingRadius.calculateInnerRadius(pipeSpec.odInch);
      final outerRadius = fittingRadius.calculateOuterRadius(pipeSpec.odInch);
      final centerRadius = fittingRadius.centerRadius;

      // Вычисляем длины дуг
      final iarc = state.pipeBendService.calculateInnerArc(
        innerRadius: innerRadius,
        angleDegrees: angleDegrees,
      );
      final carc = state.pipeBendService.calculateCenterArc(
        centerRadius: centerRadius,
        angleDegrees: angleDegrees,
      );
      final oarc = state.pipeBendService.calculateOuterArc(
        outerRadius: outerRadius,
        angleDegrees: angleDegrees,
      );

      // Форматируем результаты
      final formattedIarc = state.formatResult(iarc);
      final formattedCarc = state.formatResult(carc);
      final formattedOarc = state.formatResult(oarc);
      final formattedAngle = state.formatResult(angleDegrees);

      // TO (Take Out) равен CARC для угла 90°
      // Для других углов TO = CARC
      final takeOut = carc;
      final formattedTakeOut = state.formatResult(takeOut);

      // Отображаем результаты
      // Основной результат - это TO (CARC), так как это наиболее часто используемое значение
      state.result.value = formattedTakeOut;
      // Используем компактный формат для отображения, чтобы текст помещался на экран
      state.currentUnit.value =
          'TO: $formattedTakeOut" (I:$formattedIarc" C:$formattedCarc" O:$formattedOarc" ∠$formattedAngle°)';
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.clearExpression();
      state.updateDisplay();

      debugPrint(
        'T.O./Arc: материал $pipeMaterial, размер $pipeSize", тип $elbowTypeKey, угол $angleDegrees°',
      );
      debugPrint(
        'T.O./Arc: IARC=$formattedIarc", CARC=$formattedCarc", OARC=$formattedOarc", TO=$formattedTakeOut"',
      );
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorToArcCalculation ?? 'Error calculating T.O./Arc'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления T.O./Arc: $e');
      return true;
    }
  }

  /// Обработка функции Pipe Material (v1.3: использует новый PipeCatalog)
  Future<bool> handlePipeMaterial(CalculatorState state) async {
    if (state.context == null) {
      state.setError('Context не доступен для показа диалога'); // TODO: локализовать
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.currentUnit.value = '';
      state.updateDisplay();
      return true;
    }

    try {
      // v1.3: Используем новый PipeCatalog из scope
      final scope = Provider.of<ICalculatorScope>(state.context!, listen: false);
      final availableMaterials = scope.pipeCatalog.getAvailableMaterials();

      if (availableMaterials.isEmpty) {
        state.setError('Каталог труб пуст');
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }

      // Показываем диалог выбора материала
      final selectedMaterial = await PipeMaterialDialog.show(
        state.context!,
        materials: availableMaterials,
        selectedMaterial: state.pipeMaterial,
      );

      if (selectedMaterial != null) {
        // v1.3: Сохраняем в новое поле state.pipeMaterial
        state.pipeMaterial = selectedMaterial;

        // Если был выбран размер, проверяем его доступность для нового материала
        final sizes = scope.pipeCatalog.sizesForMaterial(selectedMaterial);
        if (state.pipeNominalInch != null &&
            state.pipeNominalInch! > 0 &&
            !sizes.contains(state.pipeNominalInch)) {
          // Размер недоступен для нового материала - сбрасываем на первый доступный
          state.pipeNominalInch = sizes.isNotEmpty ? sizes.first : null;
        }

        // Также сохраняем в legacy поле для совместимости
        state.pipeFunctionsHandler.currentPipeMaterial = selectedMaterial;
        if (state.pipeFunctionsHandler.currentPipeSize != null) {
          state.pipeFunctionsHandler.currentPipeSize = null;
          state.pipeFunctionsHandler.currentPipeSpec = null;
        }

        // ❗ КОНТРАКТ: Материал трубы НЕ должен попадать в main result
        // Материал - это контекст, он должен быть только в secondary/derived
        // Не устанавливаем state.result.value = selectedMaterial
        // Вместо этого обновляем secondary через display service (если доступен)
        // или просто сохраняем в state для использования при следующем расчете
        
        // Очищаем main result (материал не является результатом расчета)
        state.result.value = '0';
        state.currentUnit.value = '';
        state.expression.value = '';
        state.clearExpression();
        state.updateDisplay();

        debugPrint('Pipe Material: выбран материал $selectedMaterial');
        return true;
      }

      return false;
    } catch (e) {
      state.setError('${state.l10n?.errorSelectingMaterial ?? 'Error selecting material'}: $e');
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.currentUnit.value = '';
      state.updateDisplay();
      debugPrint('Ошибка выбора материала: $e');
      return true;
    }
  }

  /// Обработка функции Pipe Size (v1.3: использует новый PipeCatalog)
  Future<bool> handlePipeSize(CalculatorState state) async {
    if (state.context == null) {
      state.setError('Context не доступен для показа диалога'); // TODO: локализовать
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.currentUnit.value = '';
      state.updateDisplay();
      return true;
    }

    try {
      // v1.3: Используем новый PipeCatalog из scope
      final scope = Provider.of<ICalculatorScope>(state.context!, listen: false);

      // Проверяем, выбран ли материал (v1.3: используем state.pipeMaterial)
      String? currentMaterial = state.pipeMaterial;
      if (currentMaterial == null || currentMaterial.isEmpty) {
        // Если материал не выбран, сначала выбираем материал
        final availableMaterials = scope.pipeCatalog.getAvailableMaterials();
        if (availableMaterials.isEmpty) {
          state.setError('Каталог труб пуст'); // TODO: локализовать
          state.result.value = state.l10n?.calculatorError ?? 'Error';
          state.currentUnit.value = '';
          state.updateDisplay();
          return true;
        }

        // Показываем диалог выбора материала
        final selectedMaterial = await PipeMaterialDialog.show(
          state.context!,
          materials: availableMaterials,
        );

        if (selectedMaterial == null) {
          // Пользователь отменил выбор
          return false;
        }

        currentMaterial = selectedMaterial;
        state.pipeMaterial = selectedMaterial;
        // Также для совместимости
        state.pipeFunctionsHandler.currentPipeMaterial = selectedMaterial;
      }

      // Получаем доступные размеры для выбранного материала из нового каталога
      final availableSizes = scope.pipeCatalog.sizesForMaterial(currentMaterial);

      if (availableSizes.isEmpty) {
        state.setError(
          'Нет доступных размеров для материала $currentMaterial', // TODO: локализовать
        );
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.updateDisplay();
        return true;
      }

      // Показываем диалог выбора размера (используем старый диалог для совместимости)
      final selectedSize = await PipeSizeDialog.show(
        state.context!,
        sizes: availableSizes,
        selectedSize: (state.pipeNominalInch != null && state.pipeNominalInch! > 0) 
            ? state.pipeNominalInch 
            : null,
        material: currentMaterial,
        pipeDataService: state.pipeDataService,
      );

      if (selectedSize != null) {
        // v1.3: Сохраняем в новое поле state.pipeNominalInch
        state.pipeNominalInch = selectedSize;

        // Также для совместимости с legacy кодом
        state.pipeFunctionsHandler.currentPipeSize = selectedSize;

        // Ищем спецификацию трубы (legacy, для отображения в диалоге)
        var pipeSpec = state.pipeDataService.lookupPipe(
          currentMaterial,
          selectedSize,
        );

        // Если спецификация не найдена, создаем приблизительную
        if (pipeSpec == null) {
          pipeSpec = _createApproximatePipeSpec(
            selectedSize,
            currentMaterial,
          );
          final formattedSize = state.formatResult(selectedSize);
          state.setError(
            state.l10n?.pipeSizeNotFoundApproximate(formattedSize) ??
                'Спецификация для размера $formattedSize" не найдена. Используются приблизительные значения.',
          );
        }

        // Сохраняем данные о трубе (legacy, для совместимости)
        state.pipeFunctionsHandler.currentPipeSpec = pipeSpec;

        // Показываем информацию о трубе
        final formattedSize = state.formatResult(selectedSize);
        final formattedOd = state.formatResult(pipeSpec.odInch);
        final formattedId = state.formatResult(pipeSpec.idInch);
        final formattedWeight = state.formatResult(pipeSpec.poundPerFoot);
        final weightUnit = state.l10n?.pipeSizeWeightUnit ?? 'lb/ft';
        
        state.result.value = formattedSize;
        state.currentUnit.value = state.l10n?.pipeSizeDisplayFormat(
          formattedSize,
          formattedOd,
          formattedId,
          formattedWeight,
          weightUnit,
        ) ??
            'Размер: $formattedSize", OD: $formattedOd", ID: $formattedId", Вес: $formattedWeight $weightUnit';

        state.expression.value = '';
        state.clearExpression();

        // v1.3: После выбора размера предлагаем выбрать фитинги
        final selectedFittings = await FittingsDialog.show(
          state.context!,
          catalog: scope.fittingsCatalog,
          selectedFittings: state.selectedFittings,
        );

        if (selectedFittings != null) {
          state.selectedFittings = selectedFittings;
        }

        state.updateDisplay();

        debugPrint(
          'Pipe Size: выбран размер $selectedSize" для материала $currentMaterial',
        );
        return true;
      }

      return false;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorSelectingPipeSize ?? 'Error selecting pipe size'}: $e');
      state.currentUnit.value = '';
      state.leftUnitDisplay.value = '';
      state.rightUnitDisplay.value = '';
      state.updateDisplay();
      debugPrint('Ошибка выбора размера трубы: $e');
      return true;
    }
  }

  /// Создать приблизительную спецификацию трубы на основе номинального размера
  /// Использует стандартные формулы ANSI/ASME для оценки параметров
  PipeSpec _createApproximatePipeSpec(double nominalSize, String material) {
    // Приблизительные формулы на основе стандартов ANSI/ASME
    // OD для стандартных размеров: OD ≈ nominal + 0.5-0.625 для размеров до 12"
    double odInch;
    if (nominalSize <= 12) {
      odInch = nominalSize + 0.5 + (nominalSize * 0.01); // Базовое смещение + небольшой процент
    } else {
      odInch = nominalSize + 0.625; // Для больших размеров
    }

    // Толщина стенки: приблизительно 10-15% от номинального размера для стандартных труб
    // Минимум 0.1", максимум зависит от размера
    double thkInch = math.max(0.1, nominalSize * 0.1);
    if (nominalSize > 4) {
      thkInch = math.max(0.15, nominalSize * 0.08);
    }

    // ID = OD - 2 * толщина стенки
    final idInch = odInch - 2 * thkInch;

    // Площадь внутреннего сечения = π * (ID/2)²
    final areaSqInch = math.pi * math.pow(idInch / 2, 2);

    // Вес на фут: приблизительно на основе плотности материала и объема
    // Для стали: плотность ≈ 0.283 lb/in³
    // Объем материала на фут = π * (OD² - ID²) / 4 * 12 дюймов
    double poundPerFoot;
    if (material.toUpperCase() == 'STEEL') {
      final volumePerFoot = math.pi * (math.pow(odInch, 2) - math.pow(idInch, 2)) / 4 * 12;
      poundPerFoot = volumePerFoot * 0.283; // Плотность стали
    } else if (material.toUpperCase() == 'COPPER') {
      final volumePerFoot = math.pi * (math.pow(odInch, 2) - math.pow(idInch, 2)) / 4 * 12;
      poundPerFoot = volumePerFoot * 0.323; // Плотность меди
    } else {
      // Для других материалов используем приблизительное значение
      final volumePerFoot = math.pi * (math.pow(odInch, 2) - math.pow(idInch, 2)) / 4 * 12;
      poundPerFoot = volumePerFoot * 0.05; // Приблизительная плотность для пластика
    }

    return PipeSpec(
      nominalInch: nominalSize,
      odInch: odInch,
      idInch: idInch,
      thkInch: thkInch,
      poundPerFoot: poundPerFoot,
      areaSqInch: areaSqInch,
    );
  }

  /// Обработка функции Elbow Type
  Future<bool> handleElbowType(CalculatorState state) async {
    if (state.context == null) {
      state.setError('Context не доступен для показа диалога'); // TODO: локализовать
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.currentUnit.value = '';
      state.updateDisplay();
      return true;
    }

    try {
      // Список доступных типов отводов
      final availableElbowTypes = ['LONG_RADIUS', 'SHORT_RADIUS'];

      // Показываем диалог выбора типа отвода
      final selectedElbowType = await ElbowTypeDialog.show(
        state.context!,
        elbowTypes: availableElbowTypes,
        selectedElbowType: state.pipeFunctionsHandler.currentElbowType,
      );

      if (selectedElbowType != null) {
        // Сохраняем выбранный тип отвода
        state.pipeFunctionsHandler.currentElbowType = selectedElbowType;

        // Форматируем название для отображения
        final displayName = selectedElbowType == 'LONG_RADIUS'
            ? 'Long Radius (LR)'
            : 'Short Radius (SR)';

        state.result.value = displayName;
        state.currentUnit.value = 'Тип отвода: $displayName';
        state.expression.value = '';
        state.isConversionMode.value =
            false; // Отключаем режим конвертации после выбора типа отвода
        state.clearExpression();
        state.updateDisplay();

        debugPrint('Elbow Type: выбран тип $selectedElbowType ($displayName)');
        return true;
      }

      return false;
    } catch (e) {
      state.setError('${state.l10n?.errorSelectingElbowType ?? 'Error selecting elbow type'}: $e');
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.currentUnit.value = '';
      state.updateDisplay();
      debugPrint('Ошибка выбора типа отвода: $e');
      return true;
    }
  }

  /// Обработка функции Процент (%)
  /// 
  /// Вычисляет процент от числа по формуле: процент = число × процентное_значение / 100
  /// 
  /// Примеры использования:
  /// - 200 × 50% = 100
  /// - 150% = 1.5 (процент преобразуется в десятичную дробь)
  bool handlePercent(CalculatorState state) {
    try {
      double valueToCalculate;
      double percentValue;

      // Получаем значение для вычисления процента
      if (state.expression.value.isNotEmpty) {
        // Если есть выражение, пытаемся извлечь последнее число как процентное значение
        // и предпоследнее число как базовое значение
        final numberPattern = RegExp(r'(-?\d+\.?\d*)');
        final matches = numberPattern.allMatches(state.expression.value);
        final numbers =
            matches.map((m) => double.parse(m.group(1)!)).toList();

        if (numbers.length >= 2) {
          // Есть два или более числа - последнее это процент, предпоследнее - базовое значение
          valueToCalculate = numbers[numbers.length - 2];
          percentValue = numbers[numbers.length - 1];
        } else if (numbers.length == 1) {
          // Только одно число - используем его как процент от текущего результата
          final resultValue = state.result.value
              .replaceAll('°', '')
              .replaceAll(state.l10n?.calculatorError ?? 'Error', '0');
          valueToCalculate = double.parse(resultValue);
          percentValue = numbers[0];
        } else {
          // Нет чисел в выражении - используем текущий результат
          final resultValue = state.result.value
              .replaceAll('°', '')
              .replaceAll(state.l10n?.calculatorError ?? 'Error', '0');
          valueToCalculate = double.parse(resultValue);
          percentValue = valueToCalculate; // Процент равен самому числу
        }
      } else {
        // Нет выражения - используем текущий результат как процентное значение
        final resultValue =
            state.result.value.replaceAll('°', '').replaceAll('Ошибка', '0').trim();
        if (resultValue.isEmpty) {
          state.setError('Нет значения для вычисления процента');
          state.result.value = state.l10n?.calculatorError ?? 'Error';
          state.currentUnit.value = '';
          state.updateDisplay();
          return true;
        }
        valueToCalculate = double.parse(resultValue);
        percentValue = valueToCalculate; // Процент равен самому числу
      }

      // Вычисляем процент: результат = число × (процент / 100)
      // Если в выражении есть оператор умножения, вычисляем процент от произведения
      if (state.expression.value.contains('×') ||
          state.expression.value.contains('*')) {
        // Есть оператор умножения - вычисляем процент от произведения
        final calculatedValue = valueToCalculate * (percentValue / 100);
        final formattedResult = state.formatResult(calculatedValue);
        state.result.value = formattedResult;
        state.currentUnit.value =
            '$valueToCalculate × $percentValue% = $formattedResult';
      } else {
        // Нет оператора - просто преобразуем процент в десятичную дробь
        final calculatedValue = percentValue / 100;
        final formattedResult = state.formatResult(calculatedValue);
        state.result.value = formattedResult;
        state.currentUnit.value = '$percentValue% = $formattedResult';
      }

      state.expression.value = '';
      state.isConversionMode.value = false;
      state.clearExpression();
      state.updateDisplay();

      debugPrint(
        'Процент: $valueToCalculate × $percentValue% = ${state.result.value}',
      );
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorPercentCalculation ?? 'Error calculating percent'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления процента: $e');
      return true;
    }
  }

  /// Обработка функции Offset
  /// 
  /// Сохраняет значение OFST и вычисляет TRAV и угол, если есть RUN.
  bool handleOffset(CalculatorState state) {
    try {
      // ❗ НОВАЯ АРХИТЕКТУРА: Сброс режима дроби перед Pipe-операциями
      // (реализуется через CalculatorWM, который имеет доступ к InputModeRouter)
      
      // ❗ НОВАЯ ЛОГИКА: Активируем MeasurementInput для Pipe-кнопок
      if (!state.measurementInput.isActive) {
        state.measurementInput.reset();
        // MeasurementInput активируется при первом вводе цифры
      }
      
      final value = state.getCurrentNumericInput();
      debugPrint('handleOffset (special_functions): начало, value=$value, currentUnit=${state.currentUnit.value}');
      state.pipeFunctionsHandler.handleOffset(
        value: value,
        setResult: (v) {
          debugPrint('handleOffset: setResult вызван с $v');
          state.result.value = v;
        },
        setCurrentUnit: (v) {
          debugPrint('handleOffset: setCurrentUnit вызван с $v');
          state.currentUnit.value = v;
        },
        setError: (v) => state.setError(v),
        clearExpression: () => state.clearExpression(),
        updateDisplay: () => state.updateDisplay(),
        errorText: state.l10n?.calculatorError,
      );
      debugPrint('handleOffset (special_functions): завершено, currentUnit=${state.currentUnit.value}');
      return true;
    } catch (e, stackTrace) {
      debugPrint('handleOffset (special_functions): ОШИБКА - $e');
      debugPrint('handleOffset (special_functions): stackTrace - $stackTrace');
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorOffsetCalculation ?? 'Error processing Offset'}: $e');
      state.currentUnit.value = '';
      state.updateDisplay();
      return true;
    }
  }

  /// Обработка функции Run
  /// 
  /// Сохраняет значение RUN и вычисляет TRAV и угол, если есть OFST.
  bool handleRun(CalculatorState state) {
    try {
      // ❗ НОВАЯ АРХИТЕКТУРА: Сброс режима дроби перед Pipe-операциями
      state.resetFractionMode();
      
      // ❗ НОВАЯ ЛОГИКА: Активируем MeasurementInput для Pipe-кнопок
      if (!state.measurementInput.isActive) {
        state.measurementInput.reset();
        // MeasurementInput активируется при первом вводе цифры
      }
      
      final value = state.getCurrentNumericInput();
      state.pipeFunctionsHandler.handleRun(
        value: value,
        setResult: (v) => state.result.value = v,
        setCurrentUnit: (v) => state.currentUnit.value = v,
        setError: (v) => state.setError(v),
        clearExpression: () => state.clearExpression(),
        updateDisplay: () => state.updateDisplay(),
        errorText: state.l10n?.calculatorError,
      );
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorRunCalculation ?? 'Error processing Run'}: $e');
      state.currentUnit.value = '';
      state.updateDisplay();
      debugPrint('Ошибка обработки Run: $e');
      return true;
    }
  }

  /// Обработка функции Travel
  /// 
  /// Вычисляет недостающие значения, если есть два из трех (RUN, OFST, TRAV).
  bool handleTravel(CalculatorState state) {
    try {
      final value = state.getCurrentNumericInput();
      // Очищаем выражение перед установкой результата, чтобы clearExpression() не перезаписал result.value
      state.expression.value = '';
      // Синхронизируем ExpressionService с очищенным выражением
      state.expressionService.setExpression('');
      state.pipeFunctionsHandler.handleTravel(
        value: value,
        setResult: (v) {
          debugPrint('handleTravel: setResult вызван с $v');
          state.result.value = v;
        },
        setCurrentUnit: (v) {
          debugPrint('handleTravel: setCurrentUnit вызван с $v');
          state.currentUnit.value = v;
        },
        setError: (v) => state.setError(v),
        clearExpression: () {
          // Не вызываем clearExpression(), так как он перезаписывает result.value
          // Выражение уже очищено выше
        },
        updateDisplay: () => state.updateDisplay(),
        errorText: state.l10n?.calculatorError,
      );
      debugPrint('handleTravel: завершено, result=${state.result.value}, currentUnit=${state.currentUnit.value}');
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorTravelCalculation ?? 'Error processing Travel'}: $e');
      state.currentUnit.value = '';
      state.updateDisplay();
      debugPrint('Ошибка обработки Travel: $e');
      return true;
    }
  }

  /// Обработка функции Cutback (Conv + Run)
  /// 
  /// Вычисляет длину обрезаемой трубы (CUT) по формуле: CUT = TRAV - TO - GAP
  bool handleCutback(CalculatorState state) {
    try {
      // Получаем сохраненные значения
      final travel = state.pipeFunctionsHandler.storedTravel;
      final gap = state.pipeFunctionsHandler.storedGap ?? 0.0;
      
      // Определяем значение TO (Take Out):
      // - Если есть сохраненное значение storedCutback, используем его
      // - Иначе получаем значение из выражения и сохраняем его
      final takeOutFromExpression = state.getCurrentNumericInput();
      final storedCutback = state.pipeFunctionsHandler.storedCutback;
      final takeOut = storedCutback ?? takeOutFromExpression;
      
      // Если значение из выражения отличается от сохраненного, обновляем сохраненное значение
      if (storedCutback == null || takeOutFromExpression != storedCutback) {
        state.pipeFunctionsHandler.storedCutback = takeOut;
      }

      // Если нет TRAV, показываем ошибку
      if (travel == null) {
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.setError('Travel must be set before calculating Cutback');
        state.currentUnit.value = '';
        state.expression.value = '';
        state.isConversionMode.value = false;
        state.updateDisplay();
        debugPrint('Cutback: ошибка - Travel не установлен');
        return true;
      }

      // Вычисляем CUT = TRAV - TO - GAP
      final cut = state.pipeBendService.calculateCut(
        travel: travel,
        takeOut: takeOut,
        gap: gap,
      );

      final formattedCut = state.formatResult(cut);
      final formattedTravel = state.formatResult(travel);
      final formattedTakeOut = state.formatResult(takeOut);
      final formattedGap = state.formatResult(gap);

      // Устанавливаем результат и очищаем выражение
      // Не вызываем clearExpression(), так как он перезаписывает result.value
      state.result.value = formattedCut;
      state.currentUnit.value =
          'CUT: $formattedCut" (TRAV: $formattedTravel", TO: $formattedTakeOut", GAP: $formattedGap")';
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();

      debugPrint(
        'Cutback: TRAV=$formattedTravel", TO=$formattedTakeOut" (сохранено), GAP=$formattedGap", CUT=$formattedCut"',
      );
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorCutbackCalculation ?? 'Error calculating Cutback'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления Cutback: $e');
      return true;
    }
  }

  /// Обработка функции Welder's Gap (Conv + Offset)
  /// 
  /// Сохраняет зазор сварщика для использования в расчетах CUT.
  bool handleWeldersGap(CalculatorState state) {
    try {
      // ❗ НОВАЯ ЛОГИКА: Активируем MeasurementInput для Pipe-кнопок
      if (!state.measurementInput.isActive) {
        state.measurementInput.reset();
        // MeasurementInput активируется при первом вводе цифры
      }
      
      final gap = state.getCurrentNumericInput();

      // Сохраняем зазор в handler
      state.pipeFunctionsHandler.storedGap = gap;

      final formattedGap = state.formatResult(gap);

      // Устанавливаем результат и очищаем выражение
      // Не вызываем clearExpression(), так как он перезаписывает result.value
      state.result.value = formattedGap;
      state.currentUnit.value = "Welder's Gap: $formattedGap\"";
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();

      debugPrint("Welder's Gap: сохранен зазор $formattedGap\"");
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorWelderGapSave ?? "Error saving Welder's Gap"}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint("Ошибка сохранения Welder's Gap: $e");
      return true;
    }
  }

  /// Обработка функции Roll (Conv + Travel)
  /// 
  /// Сохраняет угол поворота трубы вокруг своей оси.
  bool handleRoll(CalculatorState state) {
    try {
      final rollAngle = state.getCurrentNumericInput();

      // Проверяем диапазон угла (0-360°)
      if (rollAngle < 0 || rollAngle > 360) {
        state.clearExpression();
        state.result.value = 'Ошибка';
        state.setError('Угол поворота должен быть в диапазоне 0-360°');
        state.currentUnit.value = '';
        state.isConversionMode.value = false;
        state.updateDisplay();
        debugPrint('Roll: ошибка - угол $rollAngle° вне допустимого диапазона 0-360°');
        return true;
      }

      // Сохраняем угол поворота в handler
      state.pipeFunctionsHandler.currentRollAngle = rollAngle;

      final formattedAngle = state.formatResult(rollAngle);

      state.result.value = formattedAngle;
      state.currentUnit.value = 'Roll: $formattedAngle°';
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.clearExpression();
      state.updateDisplay();

      debugPrint('Roll: сохранен угол поворота $formattedAngle°');
      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorRollSave ?? 'Error saving Roll'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка сохранения Roll: $e');
      return true;
    }
  }

  /// Обработка функции DMS ↔ DEG (Conv + .)
  /// 
  /// Конвертирует угол между форматами DMS (Degrees, Minutes, Seconds) и DEG (Decimal Degrees).
  bool handleDmsDegConversion(CalculatorState state) {
    try {
      // Получаем текущее значение угла
      String angleString;
      if (state.expression.value.isNotEmpty) {
        angleString = state.expression.value;
      } else {
        angleString = state.result.value.replaceAll('°', '').trim();
      }

      if (angleString.isEmpty) {
        state.setError('Нет значения угла для конвертации');
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.isConversionMode.value = false;
        state.updateDisplay();
        return true;
      }

      // Определяем формат угла
      final angleFormat = state.angleConversionService.detectAngleFormat(angleString);

      String resultString;
      String unitString;

      if (angleFormat == 'dms') {
        // Конвертируем DMS → DEG
        final decimalDegrees = state.angleConversionService.parseDmsString(angleString);
        resultString = state.formatResult(decimalDegrees);
        unitString = 'DEG: $resultString°';
        debugPrint('DMS → DEG: $angleString = $resultString°');
      } else {
        // Конвертируем DEG → DMS
        final decimalDegrees = double.parse(angleString);
        final dms = state.angleConversionService.convertDegToDms(decimalDegrees);
        final formattedDms = state.angleConversionService.formatDms(
          degrees: dms['degrees']!,
          minutes: dms['minutes']!,
          seconds: dms['seconds']!.toDouble(),
        );
        resultString = formattedDms;
        unitString = 'DMS: $resultString';
        debugPrint('DEG → DMS: $angleString° = $resultString');
      }

      state.result.value = resultString;
      state.currentUnit.value = unitString;
      state.expression.value = '';
      state.isConversionMode.value = false;
      state.clearExpression();
      state.updateDisplay();

      return true;
    } catch (e) {
      state.result.value = state.l10n?.calculatorError ?? 'Error';
      state.setError('${state.l10n?.errorDmsDegConversion ?? 'Error converting DMS ↔ DEG'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка конвертации DMS ↔ DEG: $e');
      return true;
    }
  }
}

