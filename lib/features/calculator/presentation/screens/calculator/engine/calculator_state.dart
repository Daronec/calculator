import 'package:calc/features/calculator/domain/calculation/input/token_controller.dart';
import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:calc/features/calculator/domain/services/angle_conversion_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';
import 'package:calc/features/calculator/domain/services/composite_units_service.dart';
import 'package:calc/features/calculator/domain/services/fitting_radii_service.dart';
import 'package:calc/features/calculator/domain/services/hydraulics_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_data_service.dart';
import 'package:calc/features/calculator/domain/services/special_functions_service.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service.dart';
import 'package:calc/features/calculator/domain/fittings/fitting_spec.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_display_updater.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_pipe_functions_handler.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/display_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conv_mode.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/cycle_registry.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/measurement_input_buffer.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/angle_fsm.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/physical_context.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/input_mode_type.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Состояние калькулятора для передачи между обработчиками
/// 
/// Этот класс инкапсулирует все состояние калькулятора и сервисы,
/// что позволяет обработчикам работать с единым интерфейсом.
class CalculatorState {
  // ValueNotifier для UI
  final ValueNotifier<String> expression;
  final ValueNotifier<String> result;
  final ValueNotifier<String> display;
  final ValueNotifier<String> currentUnit;
  final ValueNotifier<String> leftUnitDisplay;
  final ValueNotifier<String> rightUnitDisplay;
  final ValueNotifier<bool> isConversionMode; // Legacy: для обратной совместимости
  final ValueNotifier<ConvMode> convMode; // Новый: разделение unitConversion и resultCycle
  final ValueNotifier<String> memoryIndicator;
  final ValueNotifier<String> error;
  final ValueNotifier<String> operatorBeforeComposite;

  // Сервисы
  final ICalculatorExpressionService expressionService;
  final ICompositeUnitsService compositeUnitsService;
  final IUnitConversionService unitConversionService;
  final ISpecialFunctionsService functionsService;
  final ICalculatorDisplayService displayService;
  final ICalculatorMemoryService memoryService;
  final IPipeBendService pipeBendService;
  final IPipeDataService pipeDataService;
  final IHydraulicsService hydraulicsService;
  final IFittingRadiiService fittingRadiiService;
  final IAngleConversionService angleConversionService;

  // Обработчики
  final CalculatorPipeFunctionsHandler pipeFunctionsHandler;
  final CalculatorDisplayUpdater displayUpdater;
  
  // Функция для получения актуального displayService (для обновления после подключения DisplayController)
  ICalculatorDisplayService Function()? getDisplayService;

  // Вспомогательные поля
  String savedExpressionForCalculation;
  
  // Флаг для отслеживания, что последней была нажата кнопка Store
  // Используется для реализации Store + 0 (сохранение стоимости единицы)
  bool lastButtonWasStore = false;

  // Режим ввода чисел
  // Определяет, как интерпретируются символы ввода (/, . и т.д.)
  // ❗ КРИТИЧЕСКИ ВАЖНО: только этот режим определяет интерпретацию символов
  // Символы сами по себе НИКОГДА не определяют режим
  InputMode numberInputMode = InputMode.normal;

  // ===== TOKEN-BASED CALCULATION (v2.0) =====
  /// Контроллер токенов для безопасного вычисления
  /// 
  /// Используется вместо парсинга строки для исключения ошибок.
  /// Инициализируется в CalculatorWM.
  final TokenController? tokenController;

  // ===== PIPE SELECTION (v1.3) =====
  /// Материал трубы (steel, pvc, copper)
  /// 
  /// ❗ ПРАВИЛО: null при инициализации, выбирается пользователем явно.
  /// Дефолтные значения запрещены (UX Freeze v2).
  String? pipeMaterial;
  
  /// Номинальный размер трубы (NPS в дюймах)
  /// 
  /// ❗ ПРАВИЛО: null при инициализации, выбирается пользователем явно.
  /// Дефолтные значения запрещены (UX Freeze v2).
  double? pipeNominalInch;

  // ===== FITTINGS SELECTION (v1.3) =====
  /// Выбранные фитинги
  List<FittingSpec> selectedFittings = const [];

  // ===== CONV MODE + RESULT CYCLE (ЭТАП 2) =====
  /// Реестр циклов результатов
  final CycleRegistry cycleRegistry = CycleRegistry();

  // ===== MEASUREMENT INPUT (ЭТАП 1) =====
  /// Буфер ввода измерений (FSM)
  final MeasurementInputBuffer measurementInput = MeasurementInputBuffer();

  // ===== INPUT MODE ROUTER (НОВАЯ АРХИТЕКТУРА) =====
  /// Тип режима ввода для разделения деления и дроби
  final ValueNotifier<InputModeType> inputModeType = ValueNotifier(InputModeType.expression);
  
  /// Колбэк для сброса режима дроби (устанавливается из CalculatorWM)
  void Function()? resetFractionModeCallback;

  // ===== ANGLE / SLOPE FSM =====
  /// FSM для Angle / Slope (DEG → % → IN/FT)
  final AngleFSM angleFSM = AngleFSM();

  // ===== PHYSICAL CONTEXT =====
  /// Контекст физических величин (Flow, Velocity, Pressure)
  final PhysicalContext physicalContext = PhysicalContext();
  
  // BuildContext для показа диалогов
  // Передается из CalculatorWM при создании состояния
  final BuildContext? context;

  /// Локализация (получается из context, если доступен)
  AppLocalizations? get l10n {
    if (context != null) {
      return AppLocalizations.of(context!);
    }
    return null;
  }

  CalculatorState({
    required this.expression,
    required this.result,
    required this.display,
    required this.currentUnit,
    required this.leftUnitDisplay,
    required this.rightUnitDisplay,
    required this.isConversionMode,
    required this.memoryIndicator,
    required this.error,
    required this.operatorBeforeComposite,
    required this.expressionService,
    required this.compositeUnitsService,
    required this.unitConversionService,
    required this.functionsService,
    required this.displayService,
    required this.memoryService,
    required this.pipeBendService,
    required this.pipeDataService,
    required this.hydraulicsService,
    required this.fittingRadiiService,
    required this.angleConversionService,
    required this.pipeFunctionsHandler,
    required this.displayUpdater,
    this.savedExpressionForCalculation = '',
    this.lastButtonWasStore = false,
    this.context,
    this.getDisplayService,
    this.tokenController,
    ValueNotifier<ConvMode>? convMode,
  }) : convMode = convMode ?? ValueNotifier(ConvMode.none) {
    // Синхронизация convMode с isConversionMode для обратной совместимости
    this.convMode.addListener(() {
      // Обновляем isConversionMode при изменении convMode
      isConversionMode.value = this.convMode.value.isActive;
    });
  }

  /// Получение текущего числового ввода
  /// 
  /// Приоритет: expression > result
  /// Убирает символы градусов, ошибок и кавычек перед парсингом
  double getCurrentNumericInput() {
    if (expression.value.isNotEmpty) {
      return getCurrentValueFromExpression();
    }
    final errorText = l10n?.calculatorError ?? 'Error';
    final resultValue = result.value
        .replaceAll('°', '')
        .replaceAll(errorText, '0')
        .replaceAll('"', '')
        .trim();
    if (resultValue.isEmpty) {
      return 0.0;
    }
    try {
      return double.parse(resultValue);
    } catch (e) {
      debugPrint('Ошибка парсинга result.value: $e');
      return 0.0;
    }
  }

  /// Получение текущего значения из выражения
  /// 
  /// Извлекает последнее число из выражения, учитывая составные единицы
  double getCurrentValueFromExpression() {
    String valueToConvert = expression.value;

    // Проверяем, содержит ли выражение составные единицы
    final compositeUnitsRegex = RegExp(r"(\d+)'\s+(\d+(?:\.\d+)?)(?:\s+(\d+)/(\d+))?");
    final hasCompositeUnits = compositeUnitsRegex.hasMatch(valueToConvert);

    if (hasCompositeUnits) {
      // Если есть составные единицы, проверяем, есть ли новое значение после них
      final match = compositeUnitsRegex.firstMatch(valueToConvert);
      if (match != null) {
        final afterComposite = valueToConvert.substring(match.end).trim();
        if (afterComposite.isNotEmpty &&
            !afterComposite.startsWith(RegExp(r'[+\-*/×÷]'))) {
          // Есть новое значение после составных единиц - извлекаем его
          final newValue = afterComposite
              .replaceAll(RegExp(r'\s+'), '')
              .replaceAll("'", '')
              .replaceAll('"', '');
          if (newValue.isNotEmpty && RegExp(r'^\d').hasMatch(newValue)) {
            final numberMatch = RegExp(r'^(\d+(?:\.\d+)?)').firstMatch(newValue);
            if (numberMatch != null) {
              return double.parse(numberMatch.group(1)!);
            }
          }
        }
      }
    }

    // Извлекаем последнее число из выражения (включая знак минуса)
    // Если выражение начинается с минуса и не содержит других операторов,
    // это просто отрицательное число
    if (valueToConvert.startsWith('-') && 
        !valueToConvert.substring(1).contains(RegExp(r'[+\-*/×÷]'))) {
      // Это просто отрицательное число, например "-1"
      valueToConvert = valueToConvert.trim();
    } else {
      // Есть операторы, извлекаем последнее число
      // Ищем последнее число, которое может быть отрицательным только после оператора
      // Паттерн: число в конце, возможно с минусом, если перед ним оператор
      final numberPattern = RegExp(r'([+\-*/×÷]-?\d+\.?\d*|\d+\.?\d*)$');
      final match = numberPattern.firstMatch(valueToConvert);
      if (match != null) {
        String numberStr = match.group(1)!;
        // Если число начинается с оператора, убираем его (кроме минуса, если это знак числа)
        if (numberStr.startsWith(RegExp(r'[+*/×÷]'))) {
          numberStr = numberStr.substring(1);
        } else if (numberStr.startsWith('-')) {
          // Проверяем, это оператор вычитания или знак числа
          // Если перед минусом есть другой оператор, это знак числа
          final beforeMatch = valueToConvert.substring(0, match.start);
          if (beforeMatch.isNotEmpty) {
            final lastChar = beforeMatch[beforeMatch.length - 1];
            if (!RegExp(r'[+\-*/×÷]').hasMatch(lastChar)) {
              // Перед минусом нет оператора, значит это оператор вычитания, убираем минус
              numberStr = numberStr.substring(1);
            }
            // Иначе минус остается как знак числа
          } else {
            // Перед минусом ничего нет, значит это знак числа в начале выражения
            // Минус остается
          }
        }
        valueToConvert = numberStr;
      }
      // Убираем составные единицы, если они есть
      valueToConvert =
          valueToConvert.replaceAll(RegExp(r"'\s*\d+.*"), '').trim();
    }

    try {
      return double.parse(valueToConvert);
    } catch (e) {
      debugPrint('Ошибка парсинга значения "$valueToConvert": $e');
      return 0.0;
    }
  }

  /// Форматирование результата для отображения
  /// 
  /// Использует CalculatorDisplayUpdater для форматирования
  String formatResult(double value) {
    return displayUpdater.formatResult(value);
  }

  /// Форматирование числа для выражения (убирает .0 для целых чисел)
  String formatNumberForExpression(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    } else {
      return value.toString();
    }
  }

  /// Обновление отображения
  /// 
  /// Использует CalculatorDisplayUpdater для обновления всех элементов UI
  /// v1.3: Также обновляет DisplayController через DisplayService для нового UI
  /// 
  /// Возвращает DisplayState для логирования и отладки.
  DisplayState updateDisplay() {
    // Обновляем индикатор памяти перед обновлением отображения
    updateMemoryIndicator();
    
    // Определяем, показывается ли результат или выражение
    // Результат показывается, если expression пустое, а result не пустое и не "0"
    final isResultShown = expression.value.isEmpty && 
                         result.value.isNotEmpty && 
                         result.value != '0';
    
    final displayState = displayUpdater.updateDisplay(
      expression: expression.value,
      result: result.value,
      inputMode: numberInputMode,
      isResultShown: isResultShown,
      isConversionMode: isConversionMode.value, // 🔥 КРИТИЧЕСКИ ВАЖНО: блокируем обновление expression в Conv
      setDisplay: (v) {
        // Обновляем старый механизм (для совместимости)
        display.value = v;
        // Обновляем новый механизм через DisplayService
        // Используем актуальный displayService из scope, если доступен
        final actualDisplayService = getDisplayService?.call() ?? displayService;
        actualDisplayService.setDisplayString(v);
      },
      setLeftUnitDisplay: (v) => leftUnitDisplay.value = v,
      setRightUnitDisplay: (v) => rightUnitDisplay.value = v,
      setOperatorBeforeComposite: (v) => operatorBeforeComposite.value = v,
      updateMemoryIndicator: updateMemoryIndicator,
    );
    
    return displayState;
  }
  
  /// Обновление индикатора памяти
  void updateMemoryIndicator() {
    if (memoryService.hasMemoryValue()) {
      memoryIndicator.value = 'M';
    } else {
      memoryIndicator.value = '';
    }
  }

  /// Установка ошибки
  /// 
  /// Устанавливает текст ошибки и очищает единицы измерения
  void setError(String message) {
    error.value = message;
    currentUnit.value = '';
    leftUnitDisplay.value = '';
    rightUnitDisplay.value = '';
  }

  /// Очистка ошибки
  void clearError() {
    if (error.value.isNotEmpty) {
      error.value = '';
    }
  }

  /// Очистка выражения
  /// 
  /// Очищает выражение, но сохраняет результат, если он уже установлен
  /// (не равен '0' и не является ошибкой)
  void clearExpression() {
    expressionService.clearExpression();
    expression.value = expressionService.currentExpression;
    // Не перезаписываем result.value, если оно уже установлено
    // (не равно '0' и не является ошибкой)
    final errorText = l10n?.calculatorError ?? 'Error';
    if (result.value == '0' || result.value == errorText || result.value.isEmpty) {
      result.value = expressionService.currentResult;
    }
  }
  
  /// Очистка только выражения без изменения результата
  /// 
  /// Используется когда нужно очистить выражение, но сохранить результат вычислений
  void clearExpressionOnly() {
    expressionService.clearExpression();
    expression.value = expressionService.currentExpression;
    // Не трогаем result.value
  }

  /// Очистка всех значений
  /// 
  /// Сбрасывает выражение, результат, единицы измерения и составные единицы
  void clearAll() {
    expressionService.clearExpression();
    expression.value = '';
    result.value = '0';
    currentUnit.value = '';
    leftUnitDisplay.value = '';
    rightUnitDisplay.value = '';
    operatorBeforeComposite.value = '';
    // Сбрасываем состояние ввода дроби (явно для ясности, хотя reset() тоже это делает)
    compositeUnitsService.resetFractionState();
    compositeUnitsService.reset();
    pipeFunctionsHandler.reset();
    isConversionMode.value = false;
    convMode.value = ConvMode.none; // Сбрасываем Conv mode
    clearError();
    savedExpressionForCalculation = '';
    // Сбрасываем режим ввода чисел
    resetInputModes();
    // Сбрасываем циклы результатов (ЭТАП 2)
    cycleRegistry.clearAll();
    // Сбрасываем буфер ввода измерений (ЭТАП 1)
    measurementInput.reset();
    // Сбрасываем Angle FSM
    angleFSM.reset();
    // Сбрасываем Physical Context
    physicalContext.clear();
  }

  /// Централизованный сброс всех режимов ввода чисел
  /// 
  /// ❗ КРИТИЧЕСКИ ВАЖНО: этот метод должен вызываться в ключевых точках:
  /// - после calculate()
  /// - при нажатии бинарного оператора
  /// - при начале нового выражения после результата
  /// - при Clear/ClearAll
  /// 
  /// Это гарантирует, что режимы ввода не "утекают" между операциями.
  /// 
  /// Правило: только InputMode определяет, КАК интерпретируются символы ввода.
  /// Символы (`/`, `.` и т.д.) НИКОГДА не определяют режим автоматически.
  /// 
  /// ⚠️ ВАЖНО: Этот метод теперь просто сбрасывает режим в normal.
  /// Реальные переходы между режимами управляются через InputModePolicy.
  void resetInputModes() {
    final previousMode = numberInputMode;
    numberInputMode = InputMode.normal;
    
    // Сбрасываем состояние ввода дроби
    compositeUnitsService.resetFractionState();
    
    debugPrint(
      'resetInputModes: режим изменен с $previousMode на $numberInputMode',
    );
  }

  /// Сброс режима дроби (новая архитектура)
  ///
  /// Вызывается перед Pipe-операциями и другими действиями,
  /// которые требуют выхода из режима дроби.
  void resetFractionMode() {
    resetFractionModeCallback?.call();
  }
}

