import 'package:auto_route/auto_route.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/core/domain/entities/calculation_history_item.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:calc/features/calculator/domain/entities/properties_button_entity.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_buffer.dart';
import 'package:calc/features/calculator/domain/routing/calc_button_router.dart'
    show CalcButtonController, CalcButtonRouter;
import 'package:calc/features/calculator/domain/entities/calc_button_config.dart'
    show CalcButtonsTable;
import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/services/composite_units_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';
import 'package:calc/core/units/unit.dart' as core;
import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/volume.dart';
import 'package:calc/core/units/quantities/pressure.dart';
import 'package:calc/core/units/quantities/velocity.dart';
import 'package:calc/features/calculator/domain/units/unit.dart' as legacy;
import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_data_service.dart';
import 'package:calc/features/calculator/domain/services/paperless_tape_service.dart';
import 'package:calc/features/calculator/domain/services/angle_conversion_service.dart';
import 'package:calc/features/calculator/domain/services/button_descriptions_service.dart';
import 'package:calc/features/calculator/domain/calculator_engine.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_model.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_pipe_functions_handler.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_display_updater.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_unit_handler.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_memory_handler.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_composite_units_handler.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_special_functions_handler.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conv_mode.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/input_mode_type.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/fraction_input_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/expression_input_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/input_mode_router.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_fsm.dart';

// ❗ УДАЛЕНО: Legacy input mode policy и fraction input
// Теперь используется InputModeRouter для управления режимами ввода
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_policy.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_context.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_executor.dart';
import 'package:calc/features/calculator/domain/calculation/units/button_unit_mapper.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/button_routing_context.dart';
import 'package:calc/features/calculator/domain/calculation/ast/expression_builder.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_screen.dart';
import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:calc/features/calculator/domain/hydraulics/local_losses_calculator.dart';
import 'package:calc/features/calculator/domain/fittings/fitting_spec.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// DI factory for [CalculatorWM].
CalculatorWM defaultCalculatorWMFactory(BuildContext context) {
  final scope = context.read<ICalculatorScope>();
  final snackController = SnackQueueProvider.of(context);
  return CalculatorWM(
    CalculatorModel(repository: scope.calculatorRepository),
    snackController: snackController,
  );
}

/// Interface for [CalculatorWM].
abstract interface class ICalculatorWM implements IBaseWidgetModel {
  /// Current expression.
  ValueNotifier<String> get expression;

  /// Current result.
  ValueNotifier<String> get result;

  /// Текст ошибки вычисления.
  ValueNotifier<String> get error;

  /// Combined display (expression and result).
  ValueNotifier<String> get display;

  /// Detailed display for composite units (shows units under each number).
  ValueNotifier<String> get detailedDisplay;

  /// Is calculation in progress.
  ValueNotifier<bool> get isCalculating;

  /// Current calculator mode (true = scientific, false = basic).
  ValueNotifier<bool> get isScientificMode;

  /// Current orientation (true = landscape, false = portrait).
  ValueNotifier<bool> get isLandscape;

  /// Add character to expression.
  void addCharacter(String character);

  /// Clear expression.
  void clearExpression();

  /// Delete last character.
  void deleteLastCharacter();

  /// Calculate expression.
  Future<void> calculate();

  /// Use result as new expression.
  void useResult();

  /// Navigate to history.
  void onHistoryPressed();

  /// Navigate to paperless tape.
  void onPaperlessTapePressed();

  /// Navigate to settings.
  void onSettingsPressed();

  /// Get calculation history.
  Future<List<CalculationHistoryItem>> getHistory();

  /// Clear calculation history.
  Future<void> clearHistory();

  /// Use history item as expression.
  void useHistoryItem(CalculationHistoryItem item);

  /// Add mathematical function to expression.
  void addFunction(String function);

  /// Add mathematical constant to expression.
  void addConstant(String constant);

  /// Toggle calculator mode between basic and scientific.
  void toggleMode();

  /// Update orientation based on screen size.
  void updateOrientation(Size screenSize);

  /// Open measurement settings.
  void openMeasurementSettings();

  /// Handle button press with PropertiesButtonEntity.
  Future<void> handleButtonPress(PropertiesButtonEntity button);

  /// Handle button long-press with PropertiesButtonEntity.
  /// Long-press активирует второстепенную функцию для соответствующих типов кнопок.
  Future<void> handleButtonLongPress(PropertiesButtonEntity button);

  /// Show button description dialog.
  void showButtonDescription(PropertiesButtonEntity button);

  /// Toggle conversion mode for unit conversion.
  void toggleConversionMode();

  /// Get current conversion mode.
  ValueNotifier<bool> get isConversionMode;

  /// Get current conversion mode state (for UI).
  bool get isConvActive;

  /// Get current unit name.
  ValueNotifier<String> get currentUnit;

  /// Get unit display.
  ValueNotifier<String> get unitDisplay;

  /// Get left unit display.
  ValueNotifier<String> get leftUnitDisplay;

  /// Get right unit display.
  ValueNotifier<String> get rightUnitDisplay;

  /// Get operator before composite units (e.g., "+", "-", "*", "/").
  ValueNotifier<String> get operatorBeforeComposite;

  /// Get pipe material (for Pipe Context UX).
  String get pipeMaterial;

  /// Get pipe nominal size in inches (for Pipe Context UX).
  double get pipeNominalInch;

  /// Get memory indicator (M) - shows when memory has a value.
  ValueNotifier<String> get memoryIndicator;

  /// Calculate left unit padding.
  double calculateLeftUnitPadding();
}

/// {@macro calculator_wm.class}
/// CalculatorWM с использованием сервисов для разделения ответственности.
final class CalculatorWM
    extends BaseWidgetModel<CalculatorScreen, CalculatorModel>
    implements ICalculatorWM, CalcButtonController {
  // Сервисы (тонкие, без бизнес-логики)
  late final ICalculatorExpressionService _expressionService;
  late final ICompositeUnitsService _compositeUnitsService;

  /// DisplayService (получаем из scope, может обновиться после подключения DisplayController)
  /// Используем геттер для получения актуального значения из scope
  ICalculatorDisplayService get _displayService => _scope.displayService;
  late final IPipeDataService _pipeDataService;
  late final IPaperlessTapeService _paperlessTapeService;
  late final IUnitConversionService _unitConversionService;
  late final IAngleConversionService _angleConversionService;
  late final IButtonDescriptionsService _buttonDescriptionsService;
  late final ICalculatorScope _scope;

  // CalculatorEngine используется через _scope.calculatorEngine
  // UnitConversionService (v2) используется через _scope.unitConversionServiceV2
  // Каталоги (v1.3) используются через _scope.pipeCatalog и _scope.fittingsCatalog

  // Обработчики
  late final CalculatorPipeFunctionsHandler _pipeFunctionsHandler;
  late final CalculatorDisplayUpdater _displayUpdater;
  late final CalculatorUnitHandler _unitHandler;
  late final CalculatorMemoryHandler _memoryHandler;
  late final CalculatorCompositeUnitsHandler _compositeUnitsHandler;
  late final CalculatorSpecialFunctionsHandler _specialFunctionsHandler;

  // ❗ УДАЛЕНО: Legacy policy и fraction state
  // Теперь используется InputModeRouter для управления режимами ввода

  // ===== НОВАЯ АРХИТЕКТУРА: INPUT MODE ROUTER =====
  late final InputModeRouter _inputModeRouter;

  // Policy для управления конвертацией единиц
  final ConversionPolicy _conversionPolicy = const ConversionPolicy();

  final _expressionBuffer = ExpressionBuffer();


  // Состояние конвертации (отдельный конечный автомат)
  ConversionState _conversion = ConversionState.empty();

  // ❗ КРИТИЧЕСКИ ВАЖНО: Expression ≠ String
  // ExpressionBuilder - единственное место, где собирается выражение
  final ExpressionBuilder _expressionBuilder = ExpressionBuilder();

  // Текущее набираемое число (как строка, до коммита)
  final StringBuffer _currentNumber = StringBuffer();

  // Состояние калькулятора
  late final CalculatorState _state;

  @override
  late final ValueNotifier<String> expression = ValueNotifier<String>('');

  @override
  late final ValueNotifier<String> result = ValueNotifier<String>('0');

  @override
  late final ValueNotifier<String> error = ValueNotifier<String>('');

  @override
  late final ValueNotifier<String> display = ValueNotifier<String>('0');

  @override
  late final ValueNotifier<String> detailedDisplay = ValueNotifier<String>('');

  @override
  late final ValueNotifier<bool> isCalculating = ValueNotifier<bool>(false);

  @override
  late final ValueNotifier<bool> isScientificMode = ValueNotifier<bool>(true);

  @override
  late final ValueNotifier<bool> isLandscape = ValueNotifier<bool>(false);

  /// Режим конвертации единиц измерения
  @override
  late final ValueNotifier<bool> isConversionMode = ValueNotifier<bool>(false);

  @override
  bool get isConvActive => _state.isConversionMode.value;

  /// Название текущей единицы измерения
  @override
  late final ValueNotifier<String> currentUnit = ValueNotifier<String>('');

  /// Отображение единиц измерения для составных единиц
  @override
  late final ValueNotifier<String> unitDisplay = ValueNotifier<String>('');

  /// Отображение единицы измерения для первого значения (слева)
  @override
  late final ValueNotifier<String> leftUnitDisplay = ValueNotifier<String>('');

  /// Отображение единицы измерения для второго значения (справа)
  @override
  late final ValueNotifier<String> rightUnitDisplay = ValueNotifier<String>('');

  /// Оператор перед составным значением (например, "+", "-", "*", "/")
  @override
  late final ValueNotifier<String> operatorBeforeComposite =
      ValueNotifier<String>('');

  /// Индикатор памяти (M) - показывается, когда в памяти есть значение
  @override
  late final ValueNotifier<String> memoryIndicator = ValueNotifier<String>('');

  /// {@macro calculator_wm.class}
  CalculatorWM(super._model, {required super.snackController});

  @override
  void initWidgetModel() {
    super.initWidgetModel();

    // Получаем сервисы из scope
    _scope = context.read<ICalculatorScope>();
    _expressionService = _scope.expressionService;
    _compositeUnitsService = _scope.compositeUnitsService;
    // _displayService теперь геттер, всегда получает актуальное значение из scope
    _pipeDataService = _scope.pipeDataService;
    _paperlessTapeService = _scope.paperlessTapeService;
    _unitConversionService = _scope.conversionService;
    _angleConversionService = _scope.angleConversionService;
    _buttonDescriptionsService = _scope.buttonDescriptionsService;
    // CalculatorEngine и UnitConversionService (v2) доступны через _scope
    // Используются напрямую: _scope.calculatorEngine, _scope.unitConversionServiceV2

    // Legacy сервисы (используются только в handlers и CalculatorState, будут удалены)
    final legacyFunctionsService = _scope.functionsService;
    final legacyPipeBendService = _scope.pipeBendService;
    final legacyHydraulicsService = _scope.hydraulicsService;
    final legacyFittingRadiiService = _scope.fittingRadiiService;

    // Инициализируем обработчики (legacy, будут удалены)
    _pipeFunctionsHandler = CalculatorPipeFunctionsHandler(
      pipeBendService: legacyPipeBendService,
      pipeDataService: _pipeDataService,
      displayService: _displayService,
    );
    _displayUpdater = CalculatorDisplayUpdater(
      compositeUnitsService: _compositeUnitsService,
      displayService: _displayService, // Геттер, всегда актуальный
    );

    // Инициализируем CalculatorState
    _state = CalculatorState(
      expression: expression,
      result: result,
      display: display,
      currentUnit: currentUnit,
      leftUnitDisplay: leftUnitDisplay,
      rightUnitDisplay: rightUnitDisplay,
      isConversionMode: isConversionMode,
      memoryIndicator: memoryIndicator,
      error: error,
      operatorBeforeComposite: operatorBeforeComposite,
      expressionService: _expressionService,
      compositeUnitsService: _compositeUnitsService,
      unitConversionService: _unitConversionService,
      functionsService: legacyFunctionsService,
      displayService: _displayService,
      // Геттер, всегда актуальный
      memoryService: _scope.memoryService,
      pipeBendService: legacyPipeBendService,
      pipeDataService: _pipeDataService,
      hydraulicsService: legacyHydraulicsService,
      fittingRadiiService: legacyFittingRadiiService,
      angleConversionService: _angleConversionService,
      pipeFunctionsHandler: _pipeFunctionsHandler,
      displayUpdater: _displayUpdater,
      context: context,
      getDisplayService: () =>
          _displayService, // Геттер для получения актуального displayService
    );

    // Инициализируем остальные обработчики, передавая им CalculatorState
    _unitHandler = CalculatorUnitHandler(
      unitConversionService: _unitConversionService,
      expressionService: _expressionService,
      measurementSettingsService: model.measurementSettingsService,
    );
    _memoryHandler = CalculatorMemoryHandler(
      memoryService: _scope.memoryService,
    );
    _compositeUnitsHandler = CalculatorCompositeUnitsHandler();
    _specialFunctionsHandler = CalculatorSpecialFunctionsHandler();

    // ===== ИНИЦИАЛИЗАЦИЯ НОВОЙ АРХИТЕКТУРЫ: INPUT MODE ROUTER =====
    final fractionController = FractionInputController(
      buffer: _state.measurementInput,
      display: display,
    );
    final expressionFSM = ExpressionFSM();
    final expressionController = ExpressionInputController(
      fsm: expressionFSM,
      expression: _expressionService,
      display: display,
      expressionValue: expression,
    );
    _inputModeRouter = InputModeRouter(
      mode: _state.inputModeType,
      fraction: fractionController,
      expression: expressionController,
      // ❗ УДАЛЕНО: calculateCallback - теперь FSM управляет lifecycle через expression.onEquals()
      setDisplayResultKindCallback: (kind) {
        _displayService.setDisplayResultKind(kind);
      },
    );

    // Устанавливаем колбэк для сброса режима дроби
    _state.resetFractionModeCallback = () {
      _inputModeRouter.resetFraction();
    };

    // Обновляем индикатор памяти при инициализации
    _state.updateMemoryIndicator();
  }

  @override
  void addCharacter(String character) {
    // Если мы в процессе ввода составных единиц и вводим математический оператор,
    // выходим из режима составных единиц и показываем только оператор
    if (_state.compositeUnitsService.hasFeetInchInput &&
        _state.expressionService.isMathOperator(character)) {
      // Сохраняем текущий результат перед выходом из режима
      final currentResult = _state.result.value;

      _state.compositeUnitsService.reset();

      // Устанавливаем выражение с результатом и оператором
      _state.expression.value = currentResult + character;
      _state.result.value = '0';
      _state.currentUnit.value = '';
      unitDisplay.value =
          ''; // UI-TODO: unitDisplay должен быть в CalculatorState

      // Скрываем единицы измерения при показе оператора
      _state.leftUnitDisplay.value = '';
      _state.rightUnitDisplay.value = '';

      _state.updateDisplay();
      return;
    }

    // Если вводится цифра и результат содержит угол, сбрасываем сохраненные значения
    if (_state.expressionService.isDigit(character) &&
        _state.result.value.contains('°')) {
      _state.pipeFunctionsHandler.reset();
    }

    _state.expressionService.addCharacter(character);
    _state.expression.value = _state.expressionService.currentExpression;
    _state.updateDisplay();
  }

  @override
  void clearExpression() {
    _state.clearExpression();
    _state.compositeUnitsService.reset();
    _state.operatorBeforeComposite.value = '';
    _state.updateDisplay();
  }

  @override
  void deleteLastCharacter() {
    _state.expressionService.deleteLastCharacter();
    _state.expression.value = _state.expressionService.currentExpression;
    _state.updateDisplay();
  }

  /// Вычисление выражения (legacy метод)
  ///
  /// ⚠️ DEPRECATED: Этот метод больше НЕ должен вызываться из роутера.
  /// Используйте FSM через `_inputModeRouter.onEquals()`.
  ///
  /// Оставлен для совместимости с другими частями системы (например, Pipe-функции).
  @override
  @Deprecated('Используйте FSM через InputModeRouter.onEquals()')
  Future<void> calculate() async {
    _state.clearError();
    isCalculating.value = true;

    // Сохраняем выражение до вычисления
    var expressionValue = _state.expression.value;

    // Если выражение пустое, но есть сохраненное выражение, восстанавливаем его
    if (expressionValue.isEmpty &&
        _state.savedExpressionForCalculation.isNotEmpty) {
      expressionValue = _state.savedExpressionForCalculation;
      // Если есть новое значение в expression (после Feet), добавляем его к сохраненному выражению
      if (_state.expression.value.isNotEmpty) {
        expressionValue =
            _state.savedExpressionForCalculation +
            ' ' +
            _state.expression.value;
      }
      print(
        'calculate: восстановлено сохраненное выражение: "$expressionValue"',
      );
    }

    print('calculate: начало вычисления, expressionValue="$expressionValue"');

    // ❗ НОВАЯ АРХИТЕКТУРА: Дробь обрабатывается через InputModeRouter
    // Если мы в режиме дроби, InputModeRouter уже должен был финализировать её при нажатии "="
    // Проверяем, есть ли активная дробь в MeasurementInput
    if (_state.measurementInput.isActive &&
        _state.inputModeType.value == InputModeType.fraction) {
      final fractionValue = _state.measurementInput.finalize();
      if (fractionValue > 0 && expressionValue.isEmpty) {
        // Если есть только дробь без выражения, показываем её значение
        _state.result.value = _state.formatResult(fractionValue);
        _state.expression.value = '';
        _state.updateDisplay();
        isCalculating.value = false;
        return;
      }
    }

    try {
      if (expressionValue.isEmpty) {
        // Если выражение пустое, но есть составные единицы, вычисляем их
        if (_state.compositeUnitsService.hasFeetInchInput &&
            (_state.compositeUnitsService.feetValue > 0 ||
                _state.compositeUnitsService.inchValue > 0)) {
          // Просто отображаем текущие составные единицы как результат
          _state.updateDisplay();
          isCalculating.value = false;
          return;
        }
        isCalculating.value = false;
        return;
      }

      // Проверяем, есть ли составные единицы в выражении (формат "2' 6 + 1' 3")
      // Регулярное выражение ищет формат: число' пробел число (без кавычек)
      print(
        'calculate: проверяем выражение на составные единицы: "$expressionValue"',
      );
      final compositeUnitsRegex = RegExp(
        r"(\d+)'\s+(\d+(?:\.\d+)?)(?:\s+(\d+)/(\d+))?",
      );
      final matches = compositeUnitsRegex.allMatches(expressionValue);
      print('calculate: найдено совпадений: ${matches.length}');

      if (matches.isNotEmpty) {
        print('calculate: начинаем вычисление составных единиц');
        // Вычисляем операции с составными единицами
        double totalInches = 0.0;

        for (final match in matches) {
          final feet = double.parse(match.group(1)!);
          final inches = double.parse(match.group(2) ?? '0');
          final numerator = match.group(3) != null
              ? double.parse(match.group(3)!)
              : 0.0;
          final denominator = match.group(4) != null
              ? double.parse(match.group(4)!)
              : 0.0;

          print(
            'calculate: найдены составные единицы: $feet футов, $inches дюймов, дробь: $numerator/$denominator',
          );

          // Конвертируем в дюймы
          double valueInInches =
              _state.compositeUnitsService.feetToInches(feet) + inches;
          if (denominator > 0) {
            valueInInches += numerator / denominator;
          }

          print('calculate: значение в дюймах: $valueInInches');

          // Применяем операцию
          if (totalInches == 0.0) {
            totalInches = valueInInches;
            print('calculate: первое значение, totalInches=$totalInches');
          } else {
            // Находим оператор перед этим значением
            final beforeMatch = expressionValue.substring(0, match.start);
            print('calculate: текст перед значением: "$beforeMatch"');
            if (beforeMatch.endsWith('+')) {
              totalInches += valueInInches;
              print('calculate: сложение: $totalInches');
            } else if (beforeMatch.endsWith('-')) {
              totalInches -= valueInInches;
              print('calculate: вычитание: $totalInches');
            } else if (beforeMatch.endsWith('*') || beforeMatch.endsWith('×')) {
              totalInches *= valueInInches;
              print('calculate: умножение: $totalInches');
            } else if (beforeMatch.endsWith('/') || beforeMatch.endsWith('÷')) {
              if (valueInInches == 0) throw Exception(l10n.divisionByZeroError);
              totalInches /= valueInInches;
              print('calculate: деление: $totalInches');
            } else {
              totalInches += valueInInches; // По умолчанию сложение
              print('calculate: сложение (по умолчанию): $totalInches');
            }
          }
        }

        // Конвертируем результат обратно в составные единицы с дробью
        final compositeResult = _state.compositeUnitsService
            .convertInchesToComposite(totalInches);
        final resultFeet = compositeResult['feet']!.toInt();
        final resultInches = compositeResult['inches']!.toInt();
        final resultNumerator = compositeResult['numerator']!.toInt();
        final resultDenominator = compositeResult['denominator']!.toInt();

        print(
          'calculate: результат вычисления: totalInches=$totalInches, resultFeet=$resultFeet, resultInches=$resultInches, fraction=$resultNumerator/$resultDenominator',
        );

        // Устанавливаем результат как составные единицы с дробью
        _state.compositeUnitsService.setFeetValue(resultFeet.toDouble());
        _state.compositeUnitsService.setInchValue(resultInches.toDouble());
        _state.compositeUnitsService.setFraction(
          resultNumerator.toDouble(),
          resultDenominator.toDouble(),
        );
        _state.compositeUnitsService.enableFeetInchInput();
        _state.compositeUnitsService.enableFractionInput();

        // Форматируем результат для отображения (отображение будет обработано через _updateDisplay)
        // Формируем строку для Paperless Tape
        String resultStr = '';
        if (resultFeet > 0) {
          resultStr = '$resultFeet';
        }
        if (resultInches > 0 || resultNumerator > 0) {
          if (resultStr.isNotEmpty) {
            resultStr += ' - ';
          }
          resultStr += resultInches.toString();
          if (resultNumerator > 0 && resultDenominator > 0) {
            resultStr += ' $resultNumerator/$resultDenominator';
          }
        }
        if (resultStr.isEmpty) {
          resultStr = '0';
        }

        _state.expression.value = '';
        _state.currentUnit.value = '';
        _state.leftUnitDisplay.value = resultFeet > 0 ? 'Feet' : '';
        _state.rightUnitDisplay.value =
            (resultInches > 0 || resultNumerator > 0) ? 'Inch' : '';

        // Добавляем запись в Paperless Tape
        final tapeEntry = '$expressionValue = $resultStr';
        _paperlessTapeService.addEntry(tapeEntry);

        print('calculate: результат установлен, вызываем _updateDisplay()');
        _state.updateDisplay();
        isCalculating.value = false;
        return;
      }

      // Обычное вычисление
      // Пробуем использовать CalculatorEngine для простых случаев
      // Если выражение - просто число без операторов, используем Engine
      final isSimpleNumber = !expressionValue.contains(RegExp(r'[+\-*/×÷()]'));
      if (isSimpleNumber) {
        try {
          // Используем методы для работы с Engine
          final input = _buildCalculationInput();
          final result = _scope.calculatorEngine.calculate(input);
          _applyResult(result);

          // Добавляем запись в Paperless Tape
          final tapeEntry = '$expressionValue = ${_state.result.value}';
          _paperlessTapeService.addEntry(tapeEntry);

          isCalculating.value = false;
          return;
        } catch (e) {
          // Если не получилось, продолжаем со старой логикой
          debugPrint('Engine calculation failed, using old logic: $e');
        }
      }

      // Для сложных выражений пока используем старую логику через expressionService
      // В будущем здесь будет полная интеграция с CalculatorEngine
      final resultValue = await _state.expressionService.calculate(
        expressionValue,
      );
      _state.result.value = resultValue;

      // Очищаем выражение после вычисления, чтобы показывался результат
      _state.expression.value = '';

      // ❗ КРИТИЧЕСКИ ВАЖНО: сбрасываем все режимы ввода после вычисления
      // Это гарантирует, что после "=" калькулятор возвращается в нормальный режим
      _state.resetInputModes();

      // Добавляем запись в Paperless Tape
      final tapeEntry = '$expressionValue = $resultValue';
      print('calculate: добавляем запись в Paperless Tape: "$tapeEntry"');
      _paperlessTapeService.addEntry(tapeEntry);
      print(
        'calculate: количество записей в ленте: ${_paperlessTapeService.entryCount}',
      );

      _state.updateDisplay();
    } catch (e) {
      _state.result.value = l10n.calculatorError;
      _state.setError(l10n.calculationError(e.toString()));
      _state.currentUnit.value = '';
      unitDisplay.value =
          ''; // UI-TODO: unitDisplay должен быть в CalculatorState
      _state.leftUnitDisplay.value = '';
      _state.rightUnitDisplay.value = '';
      _state.operatorBeforeComposite.value = '';

      // Очищаем выражение даже при ошибке
      _state.expression.value = '';

      // Добавляем запись об ошибке в Paperless Tape
      final tapeEntry = '$expressionValue = Error';
      _paperlessTapeService.addEntry(tapeEntry);

      _state.updateDisplay();
    } finally {
      isCalculating.value = false;
    }

    // Очищаем сохраненное выражение после вычисления
    _state.savedExpressionForCalculation = '';
  }

  @override
  void useResult() {
    _state.expression.value = _state.result.value;
    _state.result.value = '0';
    _state.updateDisplay();
  }

  /// Построение CalculationInput для CalculatorEngine
  ///
  /// Определяет тип расчета и конвертирует все значения в SI единицы.
  /// Это граница между UI (единицы пользователя) и Engine (SI единицы).
  ///
  /// v1.3: Если выбрана труба, использует каталоги для автоматического
  /// заполнения диаметра, шероховатости и K-factors.
  CalculationInput _buildCalculationInput() {
    // v1.3: Если выбрана труба, используем каталоги для гидравлики
    if (isPipeSelected) {
      return _buildHydraulicsInputWithCatalog();
    }

    // Для простых чисел используем simple тип
    final value = _state.getCurrentNumericInput();

    return CalculationInput(
      type: CalculationType.simple,
      valueSI: value,
      params: const {},
    );
  }

  /// Построение CalculationInput для гидравлики с использованием каталогов (v1.3)
  ///
  /// Автоматически подставляет данные из каталогов:
  /// - innerDiameter_m из PipeCatalog
  /// - roughness_m из PipeCatalog
  /// - k_sum из FittingsCatalog
  ///
  /// ❗ Требует выбранной трубы (Material + Size).
  CalculationInput _buildHydraulicsInputWithCatalog() {
    // Проверяем, что труба выбрана
    if (!isPipeSelected) {
      throw StateError(
        'Pipe must be selected before hydraulics calculation. '
        'Material and Size must not be null.',
      );
    }

    // 1️⃣ Берём трубу из каталога
    final pipe = _scope.pipeCatalog.find(
      material: _state.pipeMaterial!,
      nominalInch: _state.pipeNominalInch!,
    );

    // 2️⃣ Преобразуем фитинги → LocalLoss и суммируем K
    final localLosses = _state.selectedFittings
        .map((f) => f.toLocalLoss())
        .toList();
    final kSum = LocalLossesCalculator.sumK(localLosses);

    // 3️⃣ Получаем входные значения
    // Для длины используем текущий ввод (предполагаем метры)
    // TODO: Добавить явное поле inputUnit в state и парсинг единиц
    final inputValue = _state.getCurrentNumericInput();
    final lengthSI = inputValue; // Предполагаем, что ввод уже в метрах
    // В будущем: конвертация из currentUnit через unitConversionServiceV2

    // 4️⃣ Собираем параметры ДЛЯ ENGINE (ТОЛЬКО SI)
    return CalculationInput(
      type: CalculationType.pressureLoss,
      valueSI: 0.0, // Не используется для pressureLoss
      params: {
        'length_m': lengthSI,
        'diameter_m': pipe.innerDiameter_m, // Из каталога
        'roughness_m': pipe.roughness_m, // Из каталога
        'velocity_ms': 1.0, // TODO: из state
        'density_kgm3': 1000.0, // TODO: из state (вода по умолчанию)
        'kinematicViscosity_m2s': 1e-6, // TODO: из state (вода по умолчанию)
        'k_sum': kSum, // Из каталога
      },
    );
  }

  /// Применение результата из CalculatorEngine
  ///
  /// Конвертирует результат из SI единиц в единицы отображения
  /// и обновляет UI состояние.
  ///
  /// ❗ ПРАВИЛО: Main Result ≠ Secondary Values
  /// - Main Result (valueSI) → ТОЛЬКО в result.value через updateMainResult()
  /// - Secondary Values (derived) → ТОЛЬКО в secondary display через updateSecondaryValues()
  /// - currentUnit НИКОГДА не используется для main result
  /// - leftUnitDisplay/rightUnitDisplay НИКОГДА не используются для main result
  ///
  /// Используется через _scope.unitConversionServiceV2
  void _applyResult(CalculationResult result) {
    // 1️⃣ ОШИБКА — отдельный, ранний выход
    if (!result.isSuccess) {
      _displayService.showError(result.error!.message);
      _displayService.clearSecondaryValues();

      // Очищаем выражение
      _state.expression.value = '';
      _state.currentUnit.value = '';
      _state.leftUnitDisplay.value = '';
      _state.rightUnitDisplay.value = '';

      // Обновляем state для отображения ошибки
      _state.result.value = result.error!.message;
      _state.setError(result.error!.message);

      // Обновляем отображение
      _state.updateDisplay();
      return;
    }

    // 2️⃣ УСПЕШНЫЙ ГЛАВНЫЙ РЕЗУЛЬТАТ
    // Определяем единицу отображения для главного результата
    final displayUnit = _determineDisplayUnit(result.type);

    // Конвертируем главный результат из SI в единицы отображения
    // Временно используем старый enum Unit для unitConversionServiceV2
    final legacyUnit = _convertToLegacyUnit(displayUnit);
    final mainValue = _scope.unitConversionServiceV2.fromSI(
      result.valueSI!,
      legacyUnit,
    );

    // Обновляем главный результат через displayService
    // Арифметический результат (деление, сложение и т.д.)
    _displayService.updateMainResult(
      value: mainValue,
      unit: _getUnitSymbol(displayUnit),
      kind: DisplayResultKind.arithmetic,
    );

    // Обновляем state.result (ТОЛЬКО главное значение)
    final mainValueStr = _state.formatResult(mainValue);
    _state.result.value = mainValueStr;

    // 3️⃣ SECONDARY / DERIVED VALUES
    // v1.2: Используем структурированные секции для группировки derived значений
    // v1.3: Добавляем информацию о трубе и фитингах из каталога
    if (result.derived.isNotEmpty || isPipeSelected) {
      final derivedSections = _formatDerivedSections(
        result.derived,
        result.type,
        includeCatalogInfo: isPipeSelected,
      );
      _displayService.updateSecondaryValues(derivedSections);
    } else {
      _displayService.clearSecondaryValues();
    }

    // 4️⃣ STATE UPDATE (ТОЛЬКО MAIN VALUE)
    // Очищаем выражение после вычисления
    _state.expression.value = '';

    // Очищаем currentUnit (он НЕ используется для main result)
    _state.currentUnit.value = '';

    // Очищаем leftUnitDisplay и rightUnitDisplay (они НЕ используются для main result)
    _state.leftUnitDisplay.value = '';
    _state.rightUnitDisplay.value = '';

    // Обновляем отображение
    _state.updateDisplay();
  }

  /// Форматирование derived значений в структурированные секции
  ///
  /// v1.2: Группирует related derived значения для лучшего UX.
  /// Например: Flow (Re, regime, f) и Losses (dp_dynamic, dp_local, k_sum).
  /// v1.3: Добавляет информацию о трубе и фитингах из каталога.
  List<DerivedSection> _formatDerivedSections(
    Map<String, double> derived,
    CalculationType type, {
    bool includeCatalogInfo = false,
  }) {
    final sections = <DerivedSection>[];

    // Группа Flow (для гидравлических расчётов)
    if (type == CalculationType.pressureLoss ||
        type == CalculationType.reynolds) {
      final flowItems = <DerivedItem>[];

      if (derived.containsKey('Re')) {
        final re = derived['Re']!;
        flowItems.add(DerivedItem(label: 'Re', value: _formatScientific(re)));
      }

      if (derived.containsKey('regime')) {
        final regime = derived['regime']!;
        flowItems.add(
          DerivedItem(
            label: 'Regime',
            value: regime == 0.0 ? 'Laminar' : 'Turbulent',
          ),
        );
      }

      if (derived.containsKey('f')) {
        final f = derived['f']!;
        flowItems.add(DerivedItem(label: 'f', value: f.toStringAsFixed(6)));
      }

      if (flowItems.isNotEmpty) {
        sections.add(DerivedSection(title: 'Flow', items: flowItems));
      }
    }

    // Группа Parameters (v1.3: информация о трубе и фитингах из каталога)
    if (includeCatalogInfo && type == CalculationType.pressureLoss) {
      final paramItems = <DerivedItem>[];

      try {
        if (!isPipeSelected) {
          // Труба не выбрана, пропускаем информацию о каталоге
          return sections;
        }

        final pipe = _scope.pipeCatalog.find(
          material: _state.pipeMaterial!,
          nominalInch: _state.pipeNominalInch!,
        );

        paramItems.add(
          DerivedItem(
            label: 'Pipe',
            value:
                '${_state.pipeMaterial!.toUpperCase()} ${_state.pipeNominalInch}"',
          ),
        );

        paramItems.add(
          DerivedItem(
            label: 'ID',
            value: '${(pipe.innerDiameter_m * 1000).toStringAsFixed(2)} mm',
          ),
        );

        if (derived.containsKey('k_sum')) {
          paramItems.add(
            DerivedItem(
              label: 'K Σ',
              value: derived['k_sum']!.toStringAsFixed(2),
            ),
          );
        }
      } catch (_) {
        // Каталог не найден - пропускаем
      }

      if (paramItems.isNotEmpty) {
        sections.add(DerivedSection(title: 'Parameters', items: paramItems));
      }
    }

    // Группа Losses (для pressureLoss)
    if (type == CalculationType.pressureLoss) {
      final lossesItems = <DerivedItem>[];

      if (derived.containsKey('dp_dynamic')) {
        final dpDynamic = derived['dp_dynamic']!;
        lossesItems.add(
          DerivedItem(
            label: 'Dynamic loss',
            value: '${_formatNumber(dpDynamic)} Pa',
          ),
        );
      }

      if (derived.containsKey('dp_local')) {
        final dpLocal = derived['dp_local']!;
        lossesItems.add(
          DerivedItem(
            label: 'Local loss',
            value: '${_formatNumber(dpLocal)} Pa',
          ),
        );
      }

      if (derived.containsKey('k_sum')) {
        final kSum = derived['k_sum']!;
        if (kSum > 0) {
          lossesItems.add(
            DerivedItem(label: 'K Σ', value: kSum.toStringAsFixed(3)),
          );
        }
      }

      if (lossesItems.isNotEmpty) {
        sections.add(DerivedSection(title: 'Losses', items: lossesItems));
      }
    }

    // Общие параметры (для всех типов расчётов)
    final generalItems = <DerivedItem>[];
    for (final entry in derived.entries) {
      final key = entry.key;
      final value = entry.value;

      // Пропускаем уже обработанные ключи
      if (key == 'Re' ||
          key == 'regime' ||
          key == 'f' ||
          key == 'dp_dynamic' ||
          key == 'dp_local' ||
          key == 'k_sum') {
        continue;
      }

      // Форматируем остальные значения
      generalItems.add(
        DerivedItem(
          label: _formatDerivedLabel(key),
          value: _formatDerivedValue(key, value),
        ),
      );
    }

    if (generalItems.isNotEmpty) {
      sections.add(DerivedSection(title: 'Parameters', items: generalItems));
    }

    return sections;
  }

  /// Форматирование метки для derived значения
  String _formatDerivedLabel(String key) {
    // Убираем суффиксы единиц для читаемости
    return key
        .replaceAll('_m', '')
        .replaceAll('_m2', '')
        .replaceAll('_m3', '')
        .replaceAll('_kgm3', '')
        .replaceAll('_ms', '')
        .replaceAll('_m2s', '')
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) =>
              word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
        )
        .join(' ');
  }

  /// Форматирование derived значения для secondary display
  ///
  /// Форматирует значение в зависимости от его типа (длина, площадь, объем и т.д.)
  String _formatDerivedValue(String key, double valueSI) {
    // Пока просто форматируем как число
    // В будущем: определение единицы из ключа (например, 'length_m' → метры)
    return _state.formatResult(valueSI);
  }

  /// Форматирование числа в научной нотации (для Re)
  String _formatScientific(double value) {
    if (value >= 1000) {
      final exponent = value.toStringAsExponential(1);
      return exponent.replaceAll('e+', ' × 10^').replaceAll('e-', ' × 10^-');
    }
    return value.toStringAsFixed(2);
  }

  /// Форматирование числа с пробелами в тысячах
  String _formatNumber(double value) {
    final formatted = value.toStringAsFixed(2);
    final parts = formatted.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';

    // Добавляем пробелы в тысячах
    final reversed = integerPart.split('').reversed.join();
    final withSpaces = reversed
        .replaceAllMapped(RegExp(r'(\d{3})'), (match) => '${match.group(0)} ')
        .trim()
        .split('')
        .reversed
        .join();

    if (decimalPart.isNotEmpty && decimalPart != '00') {
      return '$withSpaces.$decimalPart';
    }
    return withSpaces;
  }

  /// Определение единицы отображения из типа расчета
  ///
  /// В будущем: более сложная логика определения единицы
  /// на основе типа расчета и настроек пользователя
  core.Unit _determineDisplayUnit(CalculationType type) {
    // Пока используем текущую единицу из состояния, если она есть
    // В будущем: определение из типа расчета
    // Например: pipeVolume → cubicMeter, pressureLoss → pascal, и т.д.
    switch (type) {
      case CalculationType.pipeVolume:
        return VolumeUnits.cubicMeter;
      case CalculationType.pressureLoss:
        return PressureUnits.pascal;
      case CalculationType.flowVelocity:
        return VelocityUnits.meterPerSecond;
      case CalculationType.pipeBend:
        return LengthUnits.meter;
      default:
        return LengthUnits.meter; // По умолчанию метры
    }
  }

  /// Конвертировать новый Unit в старый enum Unit для unitConversionServiceV2
  legacy.Unit _convertToLegacyUnit(core.Unit unit) {
    // Маппинг нового Unit на старый enum Unit
    switch (unit.id) {
      // Длина
      case 'm':
        return legacy.Unit.meter;
      case 'mm':
        return legacy.Unit.millimeter;
      case 'cm':
        return legacy.Unit.centimeter;
      case 'km':
        return legacy.Unit.kilometer;
      case 'in':
        return legacy.Unit.inch;
      case 'ft':
        return legacy.Unit.foot;
      case 'yd':
        return legacy.Unit.yard;
      // Объем
      case 'm3':
        return legacy.Unit.cubicMeter;
      case 'l':
        return legacy.Unit.liter;
      case 'gal':
        return legacy.Unit.gallon;
      // Давление
      case 'pa':
        return legacy.Unit.pascal;
      case 'bar':
        return legacy.Unit.bar;
      case 'psi':
        return legacy.Unit.psi;
      case 'atm':
        return legacy.Unit.atmosphere;
      // Скорость
      case 'm_s':
        return legacy.Unit.metersPerSecond;
      default:
        return legacy.Unit.meter; // По умолчанию метры
    }
  }

  /// Получение символа единицы измерения
  String _getUnitSymbol(core.Unit unit) {
    // Используем символ из нового Unit класса
    return unit.symbol;
  }

  @override
  void onHistoryPressed() {
    // Открываем Paperless Tape так же, как Conv = (Tape)
    onPaperlessTapePressed();
  }

  @override
  void onPaperlessTapePressed() {
    context.router.push(PaperlessTapeFlowRoute());
  }

  @override
  void onSettingsPressed() async {
    // Открываем настройки - локаль обновляется напрямую через ValueNotifier в SettingsWM
    await context.router.push(SettingsRoute());
  }

  @override
  Future<List<CalculationHistoryItem>> getHistory() async {
    final result = await _scope.calculationHistoryRepository.getHistory();
    return result.map(
      (items) => items,
      failed: (failure) => <CalculationHistoryItem>[],
    );
  }

  @override
  Future<void> clearHistory() async {
    await _scope.calculationHistoryRepository.clearHistory();
  }

  @override
  void useHistoryItem(CalculationHistoryItem item) {
    _state.expression.value = item.expression;
    _state.result.value = item.result;
    _state.updateDisplay();
  }

  @override
  void addFunction(String function) {
    _state.expressionService.addFunction(function);
    _state.expression.value = _state.expressionService.currentExpression;
    _state.updateDisplay();
  }

  @override
  void addConstant(String constant) {
    // Для константы π сразу подставляем числовое значение вместо символа
    if (constant == 'π') {
      final piValue = math.pi;
      // Если результат не равен '0', это означает, что у нас есть результат вычисления
      // В этом случае очищаем выражение и результат, чтобы начать новое вычисление
      if (_state.result.value != '0' &&
          !_state.result.value.contains('°') &&
          _state.result.value != l10n.calculatorError) {
        _state.clearExpression();
        _state.expression.value = '';
        _state.result.value = '0';
      }
      // Добавляем числовое значение π в выражение с правильным форматированием
      // Ограничиваем до 5 знаков после запятой
      final piString = piValue.toStringAsFixed(5);
      if (_state.expression.value.isEmpty) {
        _state.expression.value = piString;
      } else {
        _state.expression.value += piString;
      }
      _state.expressionService.setExpression(_state.expression.value);
      // Отключаем режим конвертации после добавления константы, чтобы можно было вводить операторы и числа
      _state.isConversionMode.value = false;
      _state.updateDisplay();
    } else {
      _state.expressionService.addConstant(constant);
      _state.expression.value = _state.expressionService.currentExpression;
      // Отключаем режим конвертации после добавления константы
      _state.isConversionMode.value = false;
      _state.updateDisplay();
    }
  }

  @override
  void toggleMode() {
    isScientificMode.value = !isScientificMode.value;
  }

  @override
  void updateOrientation(Size screenSize) {
    isLandscape.value = screenSize.width > screenSize.height;
  }

  @override
  void openMeasurementSettings() {
    debugPrint('CalculatorWM: открываем настройки единиц измерения');
    context.router.push(MeasurementSettingsRoute());
  }

  // ===== v1.3: Pipe & Fittings Selection =====

  /// Обновить материал трубы
  ///
  /// ❗ ПРАВИЛО: При смене материала размер сбрасывается, если он недоступен для нового материала.
  void updatePipeMaterial(String material) {
    _state.pipeMaterial = material;
    // При смене материала может измениться список доступных размеров
    // Сбрасываем размер на первый доступный, если текущий недоступен
    final sizes = _scope.pipeCatalog.sizesForMaterial(material);
    if (_state.pipeNominalInch != null &&
        sizes.isNotEmpty &&
        !sizes.contains(_state.pipeNominalInch)) {
      _state.pipeNominalInch = sizes.first;
    } else if (sizes.isEmpty) {
      // Если для материала нет размеров, сбрасываем размер
      _state.pipeNominalInch = null;
    }
  }

  /// Обновить номинальный размер трубы
  void updatePipeNominalSize(double size) {
    _state.pipeNominalInch = size;
  }

  /// Переключить выбор фитинга
  void toggleFitting(FittingSpec fitting) {
    final list = List<FittingSpec>.from(_state.selectedFittings);

    // Проверяем, есть ли уже такой фитинг (по типу, варианту и углу)
    final index = list.indexWhere(
      (f) =>
          f.type == fitting.type &&
          f.variant == fitting.variant &&
          f.angleDeg == fitting.angleDeg,
    );

    if (index >= 0) {
      list.removeAt(index);
    } else {
      list.add(fitting);
    }

    _state.selectedFittings = list;
  }

  /// Проверить, выбран ли фитинг
  bool isFittingSelected(FittingSpec fitting) {
    return _state.selectedFittings.any(
      (f) =>
          f.type == fitting.type &&
          f.variant == fitting.variant &&
          f.angleDeg == fitting.angleDeg,
    );
  }

  /// Проверить, выбрана ли труба (Material + Size)
  ///
  /// ❗ ПРАВИЛО: Труба считается выбранной только если оба значения не null.
  /// Дефолтные значения запрещены (UX Freeze v2).
  bool get isPipeSelected =>
      _state.pipeMaterial != null &&
      _state.pipeMaterial!.isNotEmpty &&
      _state.pipeNominalInch != null &&
      _state.pipeNominalInch! > 0;

  /// Проверить, активен ли режим гидравлики (выбрана труба)
  bool get isHydraulicsMode => isPipeSelected;

  /// Получить материал трубы
  ///
  /// Возвращает пустую строку, если труба не выбрана.
  String get pipeMaterial => _state.pipeMaterial ?? '';

  /// Получить номинальный размер трубы
  ///
  /// Возвращает 0.0, если труба не выбрана.
  double get pipeNominalInch => _state.pipeNominalInch ?? 0.0;

  /// Получить выбранные фитинги
  List<FittingSpec> get selectedFittings => _state.selectedFittings;

  @override
  Future<void> handleButtonPress(PropertiesButtonEntity button) async {
    _state.clearError();
    final mainText = button.mainText;
    final secondText = button.secondText;

    print('Нажата кнопка: $mainText | $secondText');

    // Сбрасываем флаг Store, если нажата любая кнопка, кроме Store и 0
    // (0 обрабатывается отдельно для Store + 0)
    if (mainText != 'Store' && mainText != '0') {
      _state.lastButtonWasStore = false;
    }

    // 🔑 КЛЮЧЕВОЕ ПРАВИЛО: Второстепенные функции активируются ТОЛЬКО:
    // 1. Для digit + unit → ТОЛЬКО в Conv mode
    // 2. Для operator/unary/service/memory/special → ТОЛЬКО по long-press
    // ❗ Conv mode НИКОГДА не должен влиять на операторы
    // ❗ Secondary-функция никогда не должна активироваться автоматически
    final isConvMode = _state.isConversionMode.value;
    final isSecondary = _shouldUseSecondaryFunction(button, isConvMode, false);

    // ❗ НОВАЯ АРХИТЕКТУРА: Режимы ввода управляются через InputModeRouter
    // Старый метод _updateInputMode удалён

    // ❗ КРИТИЧЕСКИ ВАЖНО: если мы в режиме конвертации, обрабатываем конвертацию
    // Конвертация = отдельный конечный автомат, не смешивается с вводом
    if (_state.isConversionMode.value ||
        _state.numberInputMode == InputMode.unitConversion) {
      final config = CalcButtonsTable.findByMainText(button.mainText);
      final mainKind = config?.mainKind ?? button.mainKind;

      // Обрабатываем только цифры и единицы в режиме конвертации
      if (mainKind == CalcButtonKind.digit || mainKind == CalcButtonKind.unit) {
        _handleConversionButton(button);
        return; // Не продолжаем обычную обработку
      }

      // 🔥 КРИТИЧЕСКИ ВАЖНО: Если нажата кнопка, не относящаяся к конвертации
      // (оператор, функция и т.д.), выходим из режима конвертации без выполнения
      // НЕ очищаем conversion, чтобы можно было продолжить после повторного включения Conv
      if (mainKind == CalcButtonKind.operator ||
          mainKind == CalcButtonKind.unaryFunction ||
          mainKind == CalcButtonKind.specialFunction) {
        _state.isConversionMode.value = false;
        _exitConversionMode(clearConversion: false);
        // Продолжаем обычную обработку кнопки (не return)
      }
    }

    // ❗ НОВАЯ АРХИТЕКТУРА: Дробь обрабатывается через InputModeRouter
    // Старый метод _handleFractionInput удалён
    // Все input-события (цифры, операторы, "/") обрабатываются через CalcButtonRouter → InputModeRouter

    // ❗ КРИТИЧЕСКИ ВАЖНО: используем единую точку маршрутизации через ButtonRoutingContext
    // WM больше не знает, что такое secondaryKind и когда его можно использовать
    // Все решения принимаются через SecondaryPolicy в CalcButtonRouter
    final routingCtx = ButtonRoutingContext(
      button: button,
      inputMode: _state.numberInputMode,
      isSecondary: isSecondary,
      isLongPress: false, // Обычное нажатие, не long-press
    );

    // Используем новый метод routeWithContext для правильного роутинга
    await CalcButtonRouter.routeWithContext(routingCtx, this);

    // Обновляем отображение после обработки кнопки
    _state.updateDisplay();
  }

  /// Обработка long-press на кнопке калькулятора.
  ///
  /// Long-press активирует второстепенную функцию для:
  /// - Operator + Unary (например, ÷ → 1/x)
  /// - Service + Service (например, = → Tape)
  /// - Memory + Memory (например, Rcl → MC)
  /// - Special Function + Special Function
  /// - Digit + Service (например, 0 → Cost)
  ///
  /// Для Digit + Unit long-press не активирует secondary (только Conv mode).
  ///
  /// ❗ КРИТИЧЕСКИ ВАЖНО: используем единую точку маршрутизации через ButtonRoutingContext.
  /// WM больше не знает, что такое secondaryKind и когда его можно использовать.
  /// Все решения принимаются через SecondaryPolicy в CalcButtonRouter.
  Future<void> handleButtonLongPress(PropertiesButtonEntity button) async {
    _state.clearError();
    final mainText = button.mainText;
    final secondText = button.secondText;

    debugPrint('Long-press на кнопке: $mainText | $secondText');

    // Получаем конфигурацию кнопки
    final config = CalcButtonsTable.findByMainText(button.mainText);
    final secondaryKind = config?.secondaryKind ?? button.secondaryKind;

    // Если нет второстепенной функции, показываем описание кнопки
    if (secondaryKind == null) {
      showButtonDescription(button);
      return;
    }

    // ❗ КРИТИЧЕСКИ ВАЖНО: используем единую точку маршрутизации через ButtonRoutingContext
    // Long-press всегда запрашивает secondary, но SecondaryPolicy решает, разрешено ли это
    final routingCtx = ButtonRoutingContext(
      button: button,
      inputMode: _state.numberInputMode,
      isSecondary: true, // Long-press всегда запрашивает secondary
      isLongPress: true, // Это явный жест пользователя (long-press)
    );

    // Используем новый метод routeWithContext для правильного роутинга
    // SecondaryPolicy внутри проверит, разрешена ли secondary функция
    // Если не разрешена, роутер просто не вызовет handler, и мы покажем описание
    await CalcButtonRouter.routeWithContext(routingCtx, this);

    // Обновляем отображение после обработки кнопки
    _state.updateDisplay();
  }

  /// Определяет, нужно ли использовать второстепенную функцию кнопки.
  ///
  /// Эталонная логика активации secondary-функций:
  /// 1. Digit + Unit → secondary ТОЛЬКО в Conv mode
  /// 2. Operator/Unary/Service/Memory/Special → secondary ТОЛЬКО по long-press
  ///
  /// ❗ Conv mode НИКОГДА не должен влиять на операторы.
  /// ❗ Secondary-функция никогда не должна активироваться автоматически.
  bool _shouldUseSecondaryFunction(
    PropertiesButtonEntity button,
    bool isConvMode,
    bool isLongPress,
  ) {
    // Получаем конфигурацию кнопки из таблицы
    final config = CalcButtonsTable.findByMainText(button.mainText);

    // Если конфигурация не найдена, используем данные из entity
    final mainKind = config?.mainKind ?? button.mainKind;
    final secondaryKind = config?.secondaryKind ?? button.secondaryKind;

    // Если нет второстепенной функции, не используем её
    if (secondaryKind == null) {
      return false;
    }

    // Правило 1: Digit + Unit → secondary ТОЛЬКО в Conv mode
    // Это единственный тип, где Conv mode что-то меняет
    if (mainKind == CalcButtonKind.digit &&
        secondaryKind == CalcButtonKind.unit) {
      return isConvMode;
    }

    // Правило 2: Operator/Unary/Service/Memory/Special → secondary ТОЛЬКО по long-press
    // Conv mode НИКОГДА не должен переключать operator → unary
    if (mainKind == CalcButtonKind.operator ||
        mainKind == CalcButtonKind.unaryFunction ||
        mainKind == CalcButtonKind.service ||
        mainKind == CalcButtonKind.memory ||
        mainKind == CalcButtonKind.specialFunction) {
      return isLongPress;
    }

    // Правило 3: Digit + Service (например, 0 | Cost, • | dms←→deg)
    // Secondary активируется только по long-press
    if (mainKind == CalcButtonKind.digit &&
        secondaryKind == CalcButtonKind.service) {
      return isLongPress;
    }

    // Для остальных типов кнопок (constant и т.д.)
    // по умолчанию не используем второстепенную функцию
    return false;
  }

  /// ❗ LEGACY МЕТОД - ОБЕЗВРЕЖЕН
  ///
  /// Этот метод больше НЕ используется. Все режимы ввода управляются через InputModeRouter.
  /// Оставлен для истории, но физически не может влиять на состояние.
  ///
  /// ⚠️ Если этот метод вызывается - это архитектурная ошибка.
  @Deprecated('Используйте InputModeRouter для управления режимами ввода')
  void _updateInputMode(PropertiesButtonEntity button, bool isSecondary) {
    // ⚠️ ЗАЩИТА: Legacy метод обезврежен
    assert(() {
      debugPrint(
        '⚠️ LEGACY: _updateInputMode вызван! Это архитектурная ошибка. '
        'Все режимы ввода должны управляться через InputModeRouter. '
        'Кнопка: ${button.mainText}',
      );
      return true;
    }());
    // Метод не выполняет никаких действий - просто возвращается
    // Весь старый код удалён, так как использует удалённые классы
  }

  // ❗ УДАЛЕНО: Legacy методы _handleFractionInput, _consumeFractionIfAny, _commitCurrentNumber, _commitFraction
  // Теперь все input-события обрабатываются через InputModeRouter
  // Дробь управляется через FractionInputController и MeasurementInputBuffer

  /// Обработка конвертации единиц измерения через ConversionPolicy
  ///
  /// ❗ КРИТИЧЕСКИ ВАЖНО: конвертация = отдельный конечный автомат.
  /// Unit никогда не пишет в expression.
  /// Conversion не использует calculate().
  void _handleConversionButton(PropertiesButtonEntity button) {
    // Получаем конфигурацию кнопки
    final config = CalcButtonsTable.findByMainText(button.mainText);
    final mainKind =
        config?.mainKind ?? button.mainKind ?? CalcButtonKind.service;
    final secondaryKind = config?.secondaryKind ?? button.secondaryKind;

    // 🔥 КРИТИЧЕСКИ ВАЖНО: Если кнопка имеет mainKind=digit и secondaryKind=unit,
    // то в Conv-режиме мы должны обработать ОБА действия:
    // 1. Сначала digit (если sourceUnit ещё не установлен)
    // 2. Потом unit (если sourceUnit уже установлен, то это targetUnit)

    // Проверяем, является ли это кнопкой с digit+unit
    final isDigitUnitButton =
        mainKind == CalcButtonKind.digit &&
        secondaryKind == CalcButtonKind.unit &&
        button.secondText.isNotEmpty;

    if (isDigitUnitButton) {
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Обрабатываем digit и unit отдельно

      // 1. Сначала обрабатываем digit (ТОЛЬКО если sourceValue ещё не установлен)
      // Если sourceValue уже установлен (например, из expression при включении Conv),
      // то digit из кнопки НЕ должен его перезаписывать
      if (_conversion.sourceValue == null) {
        final digitCtx = ConversionContext(
          state: _conversion,
          buttonKind: CalcButtonKind.digit,
          isSecondary: false,
          mainText: button.mainText,
          secondText: button.secondText,
          unit: null,
        );
        _conversion = _conversionPolicy.resolve(digitCtx);
        debugPrint('[Conversion] после digit: $_conversion');
      } else {
        debugPrint(
          '[Conversion] digit пропущен, sourceValue уже установлен: ${_conversion.sourceValue}',
        );
      }

      // 2. Потом обрабатываем unit
      final unit = ButtonUnitMapper.getUnitByText(button.secondText);
      if (unit != null) {
        final unitCtx = ConversionContext(
          state: _conversion,
          buttonKind: CalcButtonKind.unit,
          isSecondary: false,
          mainText: button.mainText,
          secondText: button.secondText,
          unit: unit,
        );
        _conversion = _conversionPolicy.resolve(unitCtx);
        debugPrint('[Conversion] после unit: $_conversion');
      }

      // Применяем изменения и выходим
      if (_conversion.isReady) {
        try {
          final result = ConversionExecutor.execute(_conversion);
          debugPrint(
            '[Conversion] результат: ${_conversion.sourceValue} ${_conversion.sourceUnit?.symbol} = '
            '$result ${_conversion.targetUnit?.symbol}',
          );

          // Устанавливаем результат через DisplayService
          _displayService.updateMainResult(
            value: result,
            unit: _conversion.targetUnit?.symbol ?? '',
            kind: DisplayResultKind.arithmetic,
          );

          _state.result.value = _state.formatResult(result);
          _state.currentUnit.value = _conversion.targetUnit?.symbol ?? '';
          _state.expression.value = '';

          // Выходим из режима конвертации
          _state.isConversionMode.value = false;
          _state.numberInputMode = InputMode.normal;
          _conversion = ConversionState.empty();

          // Обновляем отображение
          _state.updateDisplay();
        } catch (e) {
          debugPrint('[Conversion] ошибка выполнения конвертации: $e');
          _state.setError('Ошибка конвертации: $e');
        }
      } else {
        debugPrint('[Conversion] $_conversion');
      }
      return;
    }

    // Обычная обработка для кнопок без digit+unit комбинации
    CalcButtonKind buttonKind = mainKind;
    core.Unit? unit;

    if (_state.isConversionMode.value &&
        secondaryKind == CalcButtonKind.unit &&
        button.secondText.isNotEmpty) {
      // В Conv-режиме unit из secondText имеет приоритет
      unit = ButtonUnitMapper.getUnitByText(button.secondText);
      if (unit != null) {
        buttonKind = CalcButtonKind.unit;
      }
    }

    // Если unit не найден в secondText, проверяем mainText
    if (unit == null) {
      unit = ButtonUnitMapper.getUnitByText(button.mainText);
      if (unit != null && mainKind == CalcButtonKind.unit) {
        buttonKind = CalcButtonKind.unit;
      }
    }

    // Создаем контекст для принятия решения
    final ctx = ConversionContext(
      state: _conversion,
      buttonKind: buttonKind,
      // Используем правильный kind (unit или digit)
      isSecondary: false,
      // В режиме конвертации secondary не используется
      mainText: button.mainText,
      secondText: button.secondText,
      unit: unit,
    );

    // Получаем решение от policy
    final nextState = _conversionPolicy.resolve(ctx);

    // Применяем изменение
    if (nextState.sourceValue != _conversion.sourceValue ||
        nextState.sourceUnit != _conversion.sourceUnit ||
        nextState.targetUnit != _conversion.targetUnit) {
      debugPrint('[Conversion] $nextState');
      _conversion = nextState;

      // Если состояние готово для конвертации, выполняем её
      if (_conversion.isReady) {
        try {
          final result = ConversionExecutor.execute(_conversion);
          debugPrint(
            '[Conversion] результат: ${_conversion.sourceValue} ${_conversion.sourceUnit?.symbol} = '
            '$result ${_conversion.targetUnit?.symbol}',
          );

          // Устанавливаем результат
          _state.result.value = _state.formatResult(result);
          _state.currentUnit.value = _conversion.targetUnit?.symbol ?? '';
          _state.expression.value = '';

          // Выходим из режима конвертации
          _state.isConversionMode.value = false;
          _state.numberInputMode = InputMode.normal;
          _conversion = ConversionState.empty();

          // Обновляем отображение
          _state.updateDisplay();
        } catch (e) {
          debugPrint('[Conversion] ошибка выполнения конвертации: $e');
          _state.setError('Ошибка конвертации: $e');
        }
        return;
      }

      // Обновляем отображение
      _state.updateDisplay();
    }
  }

  @override
  void toggleConversionMode() {
    final wasActive = _state.isConversionMode.value;
    _state.isConversionMode.value = !_state.isConversionMode.value;

    // 🔥 КРИТИЧЕСКИ ВАЖНО: Устанавливаем numberInputMode для правильного роутинга
    if (!wasActive && _state.isConversionMode.value) {
      // Включаем режим конвертации
      _state.numberInputMode = InputMode.unitConversion;
      debugPrint(
        '[Conversion] режим конвертации включен, numberInputMode = unitConversion',
      );
    } else if (wasActive && !_state.isConversionMode.value) {
      // Отключаем режим конвертации без выполнения конвертации
      // НЕ очищаем conversion, чтобы можно было продолжить после повторного включения Conv
      _exitConversionMode(clearConversion: false);
    } else if (!wasActive && _state.isConversionMode.value) {
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Если режим уже включен (повторное включение после отключения),
      // нужно восстановить numberInputMode
      if (_state.numberInputMode != InputMode.unitConversion) {
        _state.numberInputMode = InputMode.unitConversion;
        debugPrint(
          '[Conversion] восстановлен numberInputMode = unitConversion при повторном включении',
        );
      }
    }

    // Используем TokenController для входа в режим конвертации
    if (_state.tokenController != null &&
        !wasActive &&
        _state.isConversionMode.value) {
      _state.tokenController!.enterConversionMode();
    }

    // Если режим конвертации только что включен, переносим значение из expression в conversion
    if (!wasActive && _state.isConversionMode.value) {
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Переносим значение из expression в conversion ТОЛЬКО если:
      // 1. sourceValue ещё не установлен (conversion пустая)
      // 2. ИЛИ sourceValue был установлен, но потом режим был отключен (сохраняем старое значение)
      if (_conversion.sourceValue == null) {
        // Если есть выражение, получаем его числовое значение
        if (_state.expression.value.isNotEmpty) {
          final currentValue = _state.getCurrentNumericInput();
          // Переносим значение в conversion state (currentValue может быть 0, это нормально)
          _conversion = _conversion.copyWith(sourceValue: currentValue);
          debugPrint(
            '[Conversion] значение из expression перенесено в conversion: $currentValue',
          );
        }
      } else {
        debugPrint(
          '[Conversion] sourceValue уже установлен, сохраняем: ${_conversion.sourceValue}',
        );
      }
      // Очищаем выражение
      _state.expression.value = '';
      _state.expressionService.clearExpression();
    }
    _state.updateDisplay();
  }

  /// Выйти из режима конвертации без выполнения конвертации
  ///
  /// Используется при:
  /// - Повторном нажатии Conv (НЕ очищаем _conversion, чтобы можно было продолжить)
  /// - Нажатии Clear/Clear All (очищаем _conversion)
  /// - Нажатии оператора (пользователь хочет продолжить вычисления, НЕ очищаем _conversion)
  ///
  /// [clearConversion] - если true, очищает состояние конвертации, иначе сохраняет его
  void _exitConversionMode({bool clearConversion = false}) {
    _state.numberInputMode = InputMode.normal;
    if (clearConversion) {
      _conversion = ConversionState.empty();
      debugPrint(
        '[Conversion] режим конвертации выключен без выполнения конвертации, numberInputMode = normal, conversion очищена',
      );
    } else {
      debugPrint(
        '[Conversion] режим конвертации выключен без выполнения конвертации, numberInputMode = normal, conversion сохранена: $_conversion',
      );
    }
  }

  @override
  void showButtonDescription(PropertiesButtonEntity button) {
    final description = _buttonDescriptionsService.getDescription(
      button.mainText,
      button.secondText,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${button.mainText}${button.secondText.isNotEmpty && button.secondText != ' ' ? ' / ${button.secondText}' : ''}',
        ),
        content: SingleChildScrollView(
          child: Text(description ?? l10n.noDescriptionAvailable),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  double calculateLeftUnitPadding() {
    // UI-TODO: Реализовать расчет отступа для левой единицы измерения
    // Это улучшение UX для правильного позиционирования единиц измерения
    return 0.0;
  }

  // ============================================
  // РЕАЛИЗАЦИЯ CalcButtonController
  // ============================================

  @override
  void handleDigit(String digit) {
    // ⛔ ЖЁСТКОЕ ПРАВИЛО: В режиме Conv (unitConversion) цифры ЗАПРЕЩЕНЫ
    if (_state.convMode.value == ConvMode.unitConversion) {
      // Цифры запрещены в режиме конвертации единиц
      return;
    }

    // Дополнительная проверка через TokenController
    if (_state.tokenController != null &&
        _state.tokenController!.inputMode == InputMode.unitConversion) {
      // Цифры запрещены в режиме конвертации
      return;
    }

    // ❗ НОВАЯ АРХИТЕКТУРА: Используем InputModeRouter
    _inputModeRouter.onDigit(digit);
  }

  @override
  void handleOperator(String operator) {
    debugPrint('handleOperator: вызван с operator="$operator"');

    // ⚠️ ЗАЩИТНЫЙ ASSERT: Проверка правильной маршрутизации `/`
    assert(
      operator != '/' || _state.inputModeType.value == InputModeType.expression,
      'Slash "/" routed incorrectly. It should go through onSlash() when expression is empty.',
    );

    // ❗ НОВАЯ АРХИТЕКТУРА: Разделение деления и дроби
    // "/" — может быть дробной чертой ИЛИ оператором деления
    // "÷" — ВСЕГДА оператор деления
    // Все остальные операторы — арифметические

    if (operator == '/') {
      // "/" приходит как operator → InputModeRouter решает: дробь или деление
      // Передаём текущее выражение для проверки
      _inputModeRouter.onSlash(currentExpression: _state.expression.value);
      return;
    }

    // Все остальные операторы (включая "÷") — арифметические
    _inputModeRouter.onOperator(operator);
  }

  @override
  void handleUnaryFunction(String function) {
    debugPrint('handleUnaryFunction: вызван с function="$function"');
    // Унарные функции обрабатываются через специальный обработчик
    final defaultStyle = CalcButtonsTable.defaultStyle;
    final button = PropertiesButtonEntity(
      mainText: function,
      secondText: '',
      style: defaultStyle,
    );
    _specialFunctionsHandler.handleButton(button, _state);
  }

  @override
  void handleConstant(String constant) {
    // ❗ НОВАЯ АРХИТЕКТУРА: Константы добавляются в expression через ExpressionInputController
    // Сбрасываем режим дроби перед добавлением константы
    _inputModeRouter.resetFraction();

    // Добавляем константу в expression
    _expressionService.addConstant(constant);
    _state.expression.value = _expressionService.currentExpression;
    _state.updateDisplay();
  }

  @override
  void handleClear(String command) {
    // ❗ ПРАВИЛО: Clear ≠ Clear All (1:1 Pipe Trades Pro)
    if (command == 'Clear All' || command == 'ClearAll' || command == 'AC') {
      // Clear All → сбрасывает ВСЁ, кроме Prefs
      _handleClearAll();
    } else if (command == 'Clear' || command == 'C') {
      // Clear → очищает ТОЛЬКО текущий ввод
      // Выход из режима конвертации без выполнения конвертации
      // НЕ очищаем conversion, чтобы можно было продолжить после повторного включения Conv
      if (_state.isConversionMode.value) {
        _state.isConversionMode.value = false;
        _exitConversionMode(clearConversion: false);
      }
      _handleClear();
    } else {
      // Другие команды очистки (например, backspace)
      deleteLastCharacter();
    }
  }

  /// Обработка Clear (Clear Entry)
  ///
  /// Очищает ТОЛЬКО текущий ввод, НЕ трогает PipeContext, AngleFSM, Cycles.
  void _handleClear() {
    // 1. Сброс режима дроби (если активен)
    _inputModeRouter.resetFraction();

    // 2. Очистка expression
    _inputModeRouter.expression.clearEntry();

    // 3. Сброс дисплея
    _state.display.value = '0';
    _state.result.value = '0';

    // 4. НЕ трогаем:
    // - PipeContext (остаётся для CUT / TO / TRAV)
    // - AngleFSM (остаётся для Angle / Slope)
    // - Cycles (остаются для Conv + кнопка)
    // - ConvMode (остаётся активным)

    _state.updateDisplay();
  }

  /// Обработка Clear All (All Clear)
  ///
  /// Сбрасывает ВСЮ рабочую сессию, кроме Prefs.
  void _handleClearAll() {
    // Сброс режима дроби
    _inputModeRouter.resetFraction();
    // Выход из режима конвертации без выполнения конвертации
    // Clear All очищает ВСЁ, включая состояние конвертации
    if (_state.isConversionMode.value) {
      _state.isConversionMode.value = false;
      _exitConversionMode(clearConversion: true);
    }
    // Вызываем существующий clearAll, который уже обновлён
    _state.clearAll();
    _state.updateDisplay();
  }

  @override
  void handleMemory(String command) {
    // Создаём временную кнопку для обработчика памяти
    final defaultStyle = CalcButtonsTable.defaultStyle;
    final button = PropertiesButtonEntity(
      mainText: command,
      secondText: '',
      style: defaultStyle,
    );
    _memoryHandler.handleButton(button, _state);
  }

  @override
  Future<void> handleService(String command) async {
    // ❗ ПРИОРИТЕТ 1: Clear обрабатывается отдельно
    if (command == 'Clear' || command == 'C') {
      _handleClear();
      return;
    }

    // ❗ ПРИОРИТЕТ 2: `•` как десятичная точка в MeasurementInput (ЭТАП 1)
    if (command == '•' || command == '.' || command == '\u2022') {
      // Если MeasurementInput уже активен → обрабатываем десятичную точку
      if (_state.measurementInput.isActive) {
        _state.measurementInput.onDot();
        _state.display.value = _state.measurementInput.display();
        _state.updateDisplay();
        return;
      }

      // ❗ АКТИВАЦИЯ: Если выражение пустое → активируем MeasurementInput для десятичного числа
      if (_state.expression.value.isEmpty || _state.expression.value == '0') {
        _state.measurementInput.reset();
        _state.measurementInput.onDot(); // Активирует FSM и переходит в decimal
        _state.display.value = _state.measurementInput.display();
        _state.updateDisplay();
        return;
      }
    }

    // Обработка сервисных команд (Conv, Tape, Settings и т.д.)
    if (command == 'Conv') {
      _handleConvToggle();
    } else if (command == 'Tape') {
      onPaperlessTapePressed();
    } else if (command == '=') {
      // ❗ НОВАЯ АРХИТЕКТУРА: Используем InputModeRouter
      // Router сам решает: если дробь → финализирует и переключает в expression
      // Если expression → вычисляет выражение
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Ждём выполнения, чтобы вычисление произошло синхронно
      await _inputModeRouter.onEquals();
    } else {
      // Другие сервисные команды
      final defaultStyle = CalcButtonsTable.defaultStyle;
      final button = PropertiesButtonEntity(
        mainText: command,
        secondText: '',
        style: defaultStyle,
      );
      _specialFunctionsHandler.handleButton(button, _state);
    }
  }

  /// Обработка переключения Conv (циклическое: none → unitConversion → resultCycle → none)
  void _handleConvToggle() {
    final currentMode = _state.convMode.value;
    debugPrint(
      '[Conv] _handleConvToggle: currentMode=$currentMode, isConversionMode=${_state.isConversionMode.value}, numberInputMode=${_state.numberInputMode}',
    );
    
    // 🔥 КРИТИЧЕСКИ ВАЖНО: Если мы в режиме unitConversion, отключаем его напрямую
    // без перехода в resultCycle (пользователь хочет просто выйти из конвертации)
    if (currentMode == ConvMode.unitConversion) {
      debugPrint('[Conv] отключаем unitConversion режим');
      // Отключаем режим конвертации напрямую через toggleConversionMode
      // Это гарантирует правильную очистку состояния
      if (_state.isConversionMode.value) {
        toggleConversionMode(); // Это отключит режим и вызовет _exitConversionMode()
      }
      _state.convMode.value = ConvMode.none;
      debugPrint(
        '[Conv] после отключения: convMode=${_state.convMode.value}, isConversionMode=${_state.isConversionMode.value}, numberInputMode=${_state.numberInputMode}',
      );
      _state.updateDisplay();
      return;
    }
    
    // Переключаем ConvMode циклически для остальных случаев
    final newMode = _state.convMode.value.toggle();
    debugPrint('[Conv] переключили convMode на: $newMode');

    // 🔥 КРИТИЧЕСКИ ВАЖНО: Если включаем unitConversion, сначала вызываем toggleConversionMode()
    // ДО изменения convMode, чтобы избежать конфликта с listener в CalculatorState
    // Listener автоматически установит isConversionMode = true при изменении convMode,
    // но нам нужно сначала установить numberInputMode через toggleConversionMode()
    if (newMode == ConvMode.unitConversion) {
      debugPrint('[Conv] включаем unitConversion режим (до изменения convMode)');
      // Вызываем toggleConversionMode() только если isConversionMode ещё false
      // Это установит numberInputMode = unitConversion и isConversionMode = true
      if (!_state.isConversionMode.value) {
        toggleConversionMode();
      } else {
        // Если isConversionMode уже true (повторное включение после отключения),
        // просто устанавливаем numberInputMode и восстанавливаем состояние
        _state.numberInputMode = InputMode.unitConversion;
        debugPrint('[Conv] принудительно установили numberInputMode = unitConversion (повторное включение)');
        // Восстанавливаем состояние conversion, если оно было сохранено
        debugPrint('[Conv] текущее состояние conversion: $_conversion');
      }
    }
    
    // Теперь устанавливаем convMode (listener обновит isConversionMode)
    _state.convMode.value = newMode;

    // 🔥 КРИТИЧЕСКИ ВАЖНО: Если включили unitConversion, ПРИНУДИТЕЛЬНО устанавливаем numberInputMode
    // Это гарантирует правильный роутинг кнопок, даже если toggleConversionMode() не сработал
    if (_state.convMode.value == ConvMode.unitConversion) {
      // Принудительно устанавливаем numberInputMode для правильного роутинга
      _state.numberInputMode = InputMode.unitConversion;
      debugPrint(
        '[Conv] после включения: isConversionMode=${_state.isConversionMode.value}, numberInputMode=${_state.numberInputMode}, conversion=$_conversion',
      );
    } else {
      _state.updateDisplay();
    }
  }


  @override
  void handleUnit(core.Unit unit) {
    // ❗ ПРИОРИТЕТ: Если MeasurementInput активен → завершаем ввод через unit
    if (_state.measurementInput.isActive) {
      _state.measurementInput.onUnit(unit);
      final value = _state.measurementInput.finalize();

      // Если есть значение → передаём его в pipeHandler или expression
      if (value != 0.0) {
        // TODO: Передать значение в pipeHandler, если ожидается Pipe-ввод
        // Пока просто отображаем результат
        _state.display.value = _state.measurementInput.display();
      }

      _state.measurementInput.reset();
      _state.updateDisplay();
      return;
    }

    // Используем TokenController для обработки единиц измерения
    if (_state.tokenController != null) {
      final isConvMode = _state.isConversionMode.value;

      if (isConvMode) {
        // Режим конвертации: выполняем конвертацию
        _state.tokenController!.handleUnit(unit);
        // Сбрасываем режим конвертации после конвертации
        _state.isConversionMode.value = false;
      } else {
        // Обычный режим: устанавливаем единицу измерения
        _state.tokenController!.handleUnit(unit);
      }

      // Обновляем отображение после изменения единицы
      _state.updateDisplay();
    } else {
      // Fallback на старый обработчик, если tokenController не инициализирован
      final defaultStyle = CalcButtonsTable.defaultStyle;
      final button = PropertiesButtonEntity(
        mainText: unit.symbol,
        secondText: '',
        style: defaultStyle,
      );
      _unitHandler.handleUnitButton(button, _state);
    }
  }

  @override
  void handleSpecialFunction(String function) {
    // Создаём временную кнопку для обработчика специальных функций
    final defaultStyle = CalcButtonsTable.defaultStyle;
    final button = PropertiesButtonEntity(
      mainText: function,
      secondText: '',
      style: defaultStyle,
    );
    _specialFunctionsHandler.handleButton(button, _state);
  }

  // Метод calculateFromRouter() из интерфейса CalcButtonController
  // 🔥 КРИТИЧЕСКИ ВАЖНО: Должен вызывать FSM через InputModeRouter, а НЕ legacy calculate()
  @override
  Future<void> calculateFromRouter() async {
    // 🔥 КРИТИЧЕСКИ ВАЖНО: В Conv-режиме `=` выполняет конвертацию, а не вычисление выражения
    if (_state.isConversionMode.value && _conversion.isReady) {
      try {
        final result = ConversionExecutor.execute(_conversion);
        debugPrint(
          '[Conversion] результат: ${_conversion.sourceValue} ${_conversion.sourceUnit?.symbol} = '
          '$result ${_conversion.targetUnit?.symbol}',
        );

        // Устанавливаем результат через DisplayService
        _displayService.updateMainResult(
          value: result,
          unit: _conversion.targetUnit?.symbol ?? '',
          kind: DisplayResultKind.arithmetic,
        );

        _state.result.value = _state.formatResult(result);
        _state.currentUnit.value = _conversion.targetUnit?.symbol ?? '';
        _state.expression.value = '';

        // Выходим из режима конвертации
        _state.isConversionMode.value = false;
        _state.numberInputMode = InputMode.normal;
        _conversion = ConversionState.empty();

        // Обновляем отображение
        _state.updateDisplay();
        return;
      } catch (e) {
        debugPrint('[Conversion] ошибка выполнения конвертации: $e');
        _state.setError('Ошибка конвертации: $e');
        return;
      }
    }

    // ❗ НОВАЯ АРХИТЕКТУРА: Используем InputModeRouter, который вызывает FSM
    // FSM управляет lifecycle expression после `=`
    // 🔥 КРИТИЧЕСКИ ВАЖНО: Ждём выполнения, чтобы вычисление произошло синхронно
    await _inputModeRouter.onEquals();
  }

  @override
  void dispose() {
    expression.dispose();
    result.dispose();
    display.dispose();
    detailedDisplay.dispose();
    isCalculating.dispose();
    isScientificMode.dispose();
    isLandscape.dispose();
    isConversionMode.dispose();
    currentUnit.dispose();
    unitDisplay.dispose();
    leftUnitDisplay.dispose();
    rightUnitDisplay.dispose();
    operatorBeforeComposite.dispose();
    memoryIndicator.dispose();
    error.dispose();
    super.dispose();
  }
}
