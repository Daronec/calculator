import 'dart:math' as math;
import 'package:calc/features/calculator/domain/calculator_engine.dart';
import 'package:calc/features/calculator/domain/errors/calculation_error.dart';
import 'package:calc/features/calculator/domain/execution/calculation_executor.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';
import 'package:calc/features/calculator/domain/services/hydraulics_service.dart';
import 'package:calc/features/calculator/domain/services/special_functions_service.dart';
import 'package:calc/features/calculator/domain/entities/pipe_spec.dart';
import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:calc/features/calculator/domain/audit/audit_trail.dart';
import 'package:calc/features/calculator/domain/audit/audit_event.dart';
import 'package:calc/features/calculator/domain/replay/replay_engine.dart';
import 'package:calc/features/calculator/domain/replay/replay_context.dart';
import 'package:calc/features/calculator/domain/replay/replay_snapshot.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/intent.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/effect.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/wm_state.dart';
import '../spies/engine_spy.dart';
import '../spies/display_spy.dart';

/// Тестовый хелпер для интеграционных тестов калькулятора
/// 
/// Симулирует полную цепочку: UI → WM → Engine → Display
/// 
/// Использование:
/// ```dart
/// final t = CalculatorTestHarness();
/// t.press(Intent.digit('2'));
/// t.press(Intent.addFunction('+'));
/// t.press(Intent.digit('3'));
/// t.press(Intent.equals());
/// 
/// expect(t.display.mainValue, 5);
/// ```
class CalculatorTestHarness {
  /// Spy для Engine (для проверки вызовов)
  final EngineSpy engine;
  
  /// Spy для Display (для проверки обновлений)
  final DisplaySpy display;
  
  /// Audit Trail (для записи событий)
  final AuditTrail audit;
  
  /// Execution Layer (для выполнения расчетов)
  late final CalculationExecutor executor;
  
  /// Текущее состояние FSM
  WMState _currentState = WMState.idle;
  
  /// История всех эффектов
  final List<Effect> _effectHistory = [];
  
  /// ExpressionService для парсинга и вычисления выражений
  final CalculatorExpressionService expressionService;
  
  /// PipeBendService для расчетов геометрии труб
  final PipeBendService pipeBendService;
  
  /// HydraulicsService для гидравлических расчетов
  final HydraulicsService hydraulicsService;
  
  /// SpecialFunctionsService для тригонометрических функций
  final SpecialFunctionsService specialFunctionsService;
  
  /// Режим конвертации (Conv)
  bool _isConversionMode = false;
  
  /// Хранение значений для расчетов отводов
  double? _storedRun;
  double? _storedOffset;
  double? _storedTravel;
  double? _storedAngle;
  
  /// Хранение данных о текущей трубе
  String? _currentPipeMaterial;
  double? _currentPipeSize;
  PipeSpec? _currentPipeSpec;
  
  CalculatorTestHarness({
    EngineSpy? engine,
    DisplaySpy? display,
    AuditTrail? audit,
    CalculatorExpressionService? expressionService,
    PipeBendService? pipeBendService,
    HydraulicsService? hydraulicsService,
    SpecialFunctionsService? specialFunctionsService,
  })  : engine = engine ?? EngineSpy(),
        display = display ?? DisplaySpy(),
        audit = audit ?? AuditTrail(),
        expressionService = expressionService ?? CalculatorExpressionService(),
        pipeBendService = pipeBendService ?? PipeBendService(
          specialFunctions: SpecialFunctionsService(),
        ),
        hydraulicsService = hydraulicsService ?? HydraulicsService(),
        specialFunctionsService = specialFunctionsService ?? SpecialFunctionsService() {
    executor = CalculationExecutor(this.engine);
  }
  
  /// Нажать кнопку (симуляция UI)
  /// 
  /// Преобразует Intent в Effect через FSM и выполняет Effect.
  void press(Intent intent) {
    // Обновляем выражение на основе Intent
    _updateExpressionFromIntent(intent);
    
    // Записываем Intent в Audit Trail
    final previousState = _currentState;
    audit.record(AuditEvent.intent(
      name: _intentName(intent),
      data: _intentData(intent),
      contractId: 'WM_CONTRACT',
    ));
    
    // Обрабатываем Intent через FSM
    final transition = WMFSM.transition(_currentState, intent);
    _currentState = transition.newState;
    
    // Записываем переход состояния
    audit.record(AuditEvent.stateTransition(
      fromState: _stateName(previousState),
      toState: _stateName(_currentState),
      intentName: _intentName(intent),
      contractId: 'WM_CONTRACT',
      causedBy: audit.events.last.id,
    ));
    
    // Обрабатываем эффекты
    for (final effect in transition.effects) {
      _effectHistory.add(effect);
      
      // Записываем Effect в Audit Trail
      audit.record(AuditEvent.effectEmitted(
        name: _effectName(effect),
        data: _effectData(effect),
        contractId: 'WM_CONTRACT',
        causedBy: audit.events.last.id,
      ));
      
      // Выполняем Effect
      _executeEffect(effect);
    }
  }
  
  /// Обновить выражение на основе Intent
  void _updateExpressionFromIntent(Intent intent) {
    switch (intent) {
      case DigitIntent(digit: final d):
        expressionService.addCharacter(d);
        break;
      case AddFunctionIntent(function: final f):
        // Обработка точки (десятичный разделитель)
        if (f == '.') {
          expressionService.addCharacter('.');
          break;
        }
        // Обработка специальных функций
        if (f == 'Run' || f == 'Offset' || f == 'Travel') {
          // Для Run/Offset/Travel требуется режим Conv
          if (_isConversionMode) {
            _handlePipeFunction(f);
            // Очищаем выражение после сохранения значения
            expressionService.clearExpression();
            // Сбрасываем режим Conv после использования функции
            _isConversionMode = false;
          } else {
            // Если не в режиме Conv, обрабатываем как обычную функцию
            final normalized = f == '×' ? '*' : (f == '÷' ? '/' : f);
            expressionService.addCharacter(normalized);
          }
        } else if (f == 'Velocity' && _isConversionMode) {
          _handleVelocity();
          // Очищаем выражение после обработки Velocity
          expressionService.clearExpression();
          // Сбрасываем режим Conv после использования функции
          _isConversionMode = false;
        } else if (f == 'sin' || f == 'cos' || f == 'tan') {
          // Тригонометрические функции вычисляются сразу
          // Если в режиме Conv, это обратная функция
          if (_isConversionMode) {
            // Conv + sin = asin, Conv + cos = acos, Conv + tan = atan
            final inverseFunction = 'a$f';
            _handleInverseTrigonometricFunction(inverseFunction);
            _isConversionMode = false;
          } else {
            _handleTrigonometricFunction(f);
          }
        } else if (f == 'asin' || f == 'acos' || f == 'atan') {
          // Обратные тригонометрические функции вычисляются сразу
          _handleInverseTrigonometricFunction(f);
        } else if (f == 'Conv') {
          // Переключение режима конвертации
          _isConversionMode = !_isConversionMode;
        } else {
          // Нормализуем символы операторов
          if (f == '(' || f == ')') {
            expressionService.addCharacter(f);
          } else {
            final normalized = f == '×' ? '*' : (f == '÷' ? '/' : f);
            expressionService.addCharacter(normalized);
          }
        }
        break;
      case ChangePipeIntent(pipeId: final pipeId):
        // Обработка выбора трубы
        _handlePipeSelection(pipeId);
        break;
      case ClearIntent():
        expressionService.clearExpression();
        _resetPipeValues();
        break;
      case DeleteIntent():
        expressionService.deleteLastCharacter();
        break;
      default:
        // Другие Intent'ы не влияют на выражение напрямую
        break;
    }
  }
  
  /// Обработать функцию геометрии труб (Run/Offset/Travel)
  /// 
  /// Сохраняет значение из текущего выражения, затем очищает выражение.
  /// Расчет выполняется при нажатии [=].
  void _handlePipeFunction(String function) {
    // Получаем значение ДО очистки выражения
    // Важно: значение должно быть получено из выражения перед его очисткой
    final expression = expressionService.currentExpression;
    double? value;
    
    if (expression.isNotEmpty) {
      try {
        value = expressionService.evaluateWithParentheses(expression);
      } catch (e) {
        // Если не удалось вычислить, пытаемся распарсить как число
        value = double.tryParse(expression);
      }
    }
    
    if (value == null) {
      // Если выражения нет, пытаемся взять из последнего результата
      if (display.mainUpdateHistory.isNotEmpty) {
        final lastValue = display.mainUpdateHistory.last.value;
        _savePipeValue(function, lastValue);
        expressionService.clearExpression();
        return;
      }
      return;
    }
    
    // Сохраняем значение
    _savePipeValue(function, value);
    
    // Очищаем выражение после сохранения
    expressionService.clearExpression();
  }
  
  /// Сохранить значение для функции геометрии труб
  void _savePipeValue(String function, double value) {
    switch (function) {
      case 'Run':
        _storedRun = value;
        break;
      case 'Offset':
        _storedOffset = value;
        break;
      case 'Travel':
        _storedTravel = value;
        break;
    }
  }
  
  /// Вычислить геометрию трубы на основе сохраненных значений
  /// 
  /// Вызывается при нажатии [=] если есть сохраненные значения Run/Offset/Travel
  void _calculatePipeGeometry() {
    // Если есть Run и Offset, вычисляем Travel и Angle
    if (_storedRun != null && _storedOffset != null) {
      try {
        _storedTravel = pipeBendService.calculateTravelFromRunOffset(
          run: _storedRun!,
          offset: _storedOffset!,
        );
        _storedAngle = pipeBendService.calculateAngleFromRunOffset(
          run: _storedRun!,
          offset: _storedOffset!,
        );
      } catch (e) {
        // Ошибка будет обработана в _handleCalculate
        rethrow;
      }
    }
  }
  
  /// Обработать тригонометрическую функцию (sin, cos, tan)
  /// 
  /// Вычисляется сразу при нажатии функции, без [=]
  void _handleTrigonometricFunction(String function) {
    final value = _getCurrentNumericValue();
    if (value == null) {
      display.showError('Введите значение угла');
      display.clearSecondaryValues();
      return;
    }
    
    try {
      double result;
      switch (function) {
        case 'sin':
          result = specialFunctionsService.sin(value);
          break;
        case 'cos':
          result = specialFunctionsService.cos(value);
          break;
        case 'tan':
          result = specialFunctionsService.tan(value);
          break;
        default:
          return;
      }
      
      display.updateMainResult(
        value: result,
        unit: '',
      );
      
      // Очищаем выражение после вычисления
      expressionService.clearExpression();
    } catch (e) {
      display.showError('Ошибка расчета: $e');
      display.clearSecondaryValues();
    }
  }
  
  /// Обработать обратную тригонометрическую функцию (asin, acos, atan)
  /// 
  /// Вычисляется сразу при нажатии функции, без [=]
  /// Результат в градусах
  void _handleInverseTrigonometricFunction(String function) {
    final value = _getCurrentNumericValue();
    if (value == null) {
      display.showError('Введите значение');
      display.clearSecondaryValues();
      return;
    }
    
    try {
      double result;
      switch (function) {
        case 'asin':
          result = specialFunctionsService.asin(value);
          break;
        case 'acos':
          result = specialFunctionsService.acos(value);
          break;
        case 'atan':
          result = specialFunctionsService.atan(value);
          break;
        default:
          return;
      }
      
      display.updateMainResult(
        value: result,
        unit: 'deg',
      );
      
      // Очищаем выражение после вычисления
      expressionService.clearExpression();
    } catch (e) {
      display.showError('Ошибка расчета: $e');
      display.clearSecondaryValues();
    }
  }
  
  /// Обработать функцию Velocity (Conv + Velocity)
  void _handleVelocity() {
    if (!_isConversionMode) return;
    
    final value = _getCurrentNumericValue();
    if (value == null) {
      display.showError('Введите значение расхода (GPM)');
      return;
    }
    
    // Требуется выбранная труба для расчета скорости
    if (_currentPipeSpec == null) {
      display.showError('Сначала выберите материал и размер трубы');
      return;
    }
    
    try {
      final gpm = value;
      final idInch = _currentPipeSpec!.idInch;
      final velocityFps = hydraulicsService.velocityFromGpm(
        gpm: gpm,
        idInch: idInch,
      );
      
      display.updateMainResult(
        value: velocityFps,
        unit: 'fps',
      );
      
      // Обновляем secondary значения
      display.updateSecondaryValues([
        DerivedSection(
          title: 'Hydraulics',
          items: [
            DerivedItem(label: 'Velocity', value: '${velocityFps.toStringAsFixed(2)} fps'),
            DerivedItem(label: 'GPM', value: '${gpm.toStringAsFixed(2)}'),
            DerivedItem(label: 'ID', value: '${idInch.toStringAsFixed(3)}"'),
          ],
        ),
      ]);
    } catch (e) {
      display.showError('Ошибка расчета скорости: $e');
    }
  }
  
  /// Обработать выбор трубы
  void _handlePipeSelection(String pipeId) {
    // Упрощенная версия: pipeId может быть материалом или размером
    // В реальности это обрабатывается через PipeDataService
    if (pipeId == 'STEEL' || pipeId == 'PVC' || pipeId == 'COPPER') {
      _currentPipeMaterial = pipeId;
    } else {
      // Пытаемся распарсить как размер
      final size = double.tryParse(pipeId);
      if (size != null) {
        _currentPipeSize = size;
        // В реальности здесь нужно загрузить PipeSpec из PipeDataService
        // Для тестов используем упрощенную версию
        _currentPipeSpec = PipeSpec(
          nominalInch: size,
          odInch: size + 0.5, // Упрощенная версия
          idInch: size - 0.2, // Упрощенная версия
          thkInch: 0.1,
          poundPerFoot: 10.0,
          areaSqInch: math.pi * math.pow((size - 0.2) / 2, 2),
        );
      }
    }
  }
  
  /// Получить текущее числовое значение из выражения
  double? _getCurrentNumericValue() {
    final expression = expressionService.currentExpression;
    if (expression.isEmpty) return null;
    
    try {
      return expressionService.evaluateWithParentheses(expression);
    } catch (e) {
      return null;
    }
  }
  
  /// Сбросить значения геометрии труб
  void _resetPipeValues() {
    _storedRun = null;
    _storedOffset = null;
    _storedTravel = null;
    _storedAngle = null;
  }
  
  /// Выполнить эффект
  void _executeEffect(Effect effect) {
    switch (effect) {
      case CalculateEffect():
        _handleCalculate();
        
      case UpdateDisplayEffect(display: final displayValue):
        _handleUpdateDisplay(displayValue);
        
      case ShowErrorEffect(error: final error):
        _handleShowError(error);
        
      case ClearDisplayEffect():
        _handleClearDisplay();
        
      case NavigateEffect():
        // Навигация не обрабатывается в интеграционных тестах
        break;
        
      case UpdateStateEffect():
        // Обновление состояния не обрабатывается в интеграционных тестах
        break;
    }
  }
  
  /// Обработать эффект CALCULATE
  void _handleCalculate() {
    // Формируем CalculationInput из текущего выражения
    // Упрощенная версия - в реальности это делается через ExpressionService
    final input = _buildCalculationInput();
    
    // Записываем вызов Engine в Audit Trail
    audit.record(AuditEvent.engineCall(
      data: {
        'type': input.type.name,
        'valueSI': input.valueSI,
        'params': input.params,
      },
      contractId: 'ENGINE_CONTRACT',
      causedBy: audit.events.last.id,
    ));
    
    // Выполняем расчет через Execution Layer
    final result = executor.execute(input);
    
    // Записываем результат Engine в Audit Trail
    audit.record(AuditEvent.engineResult(
      name: result.isSuccess ? 'SUCCESS' : 'FAILURE',
      data: {
        'valueSI': result.valueSI,
        'type': result.type.name,
        'derived': result.derived,
        'error': result.error?.message,
      },
      contractId: 'ENGINE_CONTRACT',
      causedBy: audit.events.last.id,
    ));
    
    // Обновляем Display на основе результата
    if (result.isSuccess && result.valueSI != null) {
      display.updateMainResult(
        value: result.valueSI!,
        unit: _getUnitForType(result.type),
      );
      
      // Записываем обновление Display в Audit Trail
      audit.record(AuditEvent.displayUpdate(
        name: 'updateMainResult',
        data: {
          'value': result.valueSI!,
          'unit': _getUnitForType(result.type),
        },
        contractId: 'DISPLAY_CONTRACT',
        causedBy: audit.events.last.id,
      ));
      
      // Обновляем secondary значения, если есть derived
      if (result.derived.isNotEmpty) {
        // Формируем DerivedSection из derived значений
        final items = <DerivedItem>[];
        
        // Для геометрии труб
        if (result.type == CalculationType.pipeBend) {
          if (result.derived.containsKey('run')) {
            items.add(DerivedItem(
              label: 'Run',
              value: result.derived['run']!.toStringAsFixed(2),
            ));
          }
          if (result.derived.containsKey('offset')) {
            items.add(DerivedItem(
              label: 'Offset',
              value: result.derived['offset']!.toStringAsFixed(2),
            ));
          }
          if (result.derived.containsKey('travel')) {
            items.add(DerivedItem(
              label: 'Travel',
              value: result.derived['travel']!.toStringAsFixed(2),
            ));
          }
          if (result.derived.containsKey('angle')) {
            items.add(DerivedItem(
              label: 'Angle',
              value: '${result.derived['angle']!.toStringAsFixed(2)}°',
            ));
          }
          
          if (items.isNotEmpty) {
            display.updateSecondaryValues([
              DerivedSection(title: 'Geometry', items: items),
            ]);
          }
        } else {
          // Для других типов расчетов
          result.derived.forEach((key, value) {
            items.add(DerivedItem(
              label: key,
              value: value.toStringAsFixed(4),
            ));
          });
          
          if (items.isNotEmpty) {
            display.updateSecondaryValues([
              DerivedSection(title: 'Derived', items: items),
            ]);
          }
        }
      }
      
      // Переходим в состояние READY после успешного расчета
      _currentState = WMState.ready;
    } else if (result.error != null) {
      // Очищаем secondary значения при ошибке
      display.clearSecondaryValues();
      
      display.showError(result.error!.message);
      
      // Записываем ошибку Display в Audit Trail
      audit.record(AuditEvent.displayUpdate(
        name: 'showError',
        data: {
          'error': result.error!.message,
        },
        contractId: 'DISPLAY_CONTRACT',
        causedBy: audit.events.last.id,
      ));
      
      // Переходим в состояние ERROR
      _currentState = WMState.error;
    }
  }
  
  /// Обработать эффект UPDATE_DISPLAY
  void _handleUpdateDisplay(String displayValue) {
    // В реальности это обновляет отображение, но для тестов это не критично
    // Выражение уже обновлено через _updateExpressionFromIntent
  }
  
  /// Обработать эффект SHOW_ERROR
  void _handleShowError(String error) {
    display.showError(error);
    
    // Записываем ошибку Display в Audit Trail
    audit.record(AuditEvent.displayUpdate(
      name: 'showError',
      data: {
        'error': error,
      },
      contractId: 'DISPLAY_CONTRACT',
      causedBy: audit.events.last.id,
    ));
  }
  
  /// Обработать эффект CLEAR_DISPLAY
  void _handleClearDisplay() {
    expressionService.clearExpression();
    display.clearDisplay();
    display.clearSecondaryValues();
  }
  
  /// Построить CalculationInput из текущего выражения
  /// 
  /// Использует ExpressionService для парсинга и вычисления
  /// Также проверяет, есть ли сохраненные значения для геометрии труб
  /// 
  /// Приоритет: сохраненные значения Run/Offset/Travel имеют приоритет над выражением
  CalculationInput _buildCalculationInput() {
    // Проверяем, есть ли сохраненные значения для геометрии труб
    // Если есть, вычисляем Travel и возвращаем результат
    if (_storedRun != null && _storedOffset != null) {
      try {
        _calculatePipeGeometry();
        
        // Если Travel не был вычислен, возвращаем ошибку
        if (_storedTravel == null) {
          engine.mockResult = CalculationResult.failure(
            error: CalculationError('Не удалось вычислить Travel из Run и Offset'),
            type: CalculationType.pipeBend,
          );
          
          return CalculationInput(
            type: CalculationType.pipeBend,
            valueSI: 0.0,
          );
        }
        
        // Возвращаем результат Travel
        engine.mockResult = CalculationResult.success(
          valueSI: _storedTravel!,
          type: CalculationType.pipeBend,
          derived: {
            'run': _storedRun!,
            'offset': _storedOffset!,
            'travel': _storedTravel!,
            'angle': _storedAngle ?? 0.0,
          },
        );
        
        return CalculationInput(
          type: CalculationType.pipeBend,
          valueSI: _storedTravel!,
          params: {
            'run': _storedRun!,
            'offset': _storedOffset!,
          },
        );
      } catch (e) {
        engine.mockResult = CalculationResult.failure(
          error: CalculationError('Ошибка расчета геометрии: $e'),
          type: CalculationType.pipeBend,
        );
        
        return CalculationInput(
          type: CalculationType.pipeBend,
          valueSI: 0.0,
        );
      }
    }
    
    // Если нет сохраненных значений, вычисляем обычное выражение
    final expression = expressionService.currentExpression;
    
    if (expression.isEmpty) {
      return CalculationInput(
        type: CalculationType.simple,
        valueSI: 0.0,
      );
    }
    
    // Вычисляем выражение через ExpressionService
    // В реальности это делается асинхронно, но для тестов делаем синхронно
    try {
      // Используем синхронную версию evaluateWithParentheses
      final result = expressionService.evaluateWithParentheses(expression);
      
      // Для простых расчетов Engine просто возвращает valueSI
      // Но для интеграционных тестов мы можем использовать мокированный Engine
      // или напрямую обновлять Display с результатом
      
      // Настраиваем EngineSpy для возврата правильного результата
      engine.mockResult = CalculationResult.success(
        valueSI: result,
        type: CalculationType.simple,
      );
      
      return CalculationInput(
        type: CalculationType.simple,
        valueSI: result,
      );
    } catch (e) {
      // В случае ошибки возвращаем input, который приведет к ошибке в Engine
      engine.mockResult = CalculationResult.failure(
        error: CalculationError('Ошибка вычисления: $e'),
        type: CalculationType.simple,
      );
      
      return CalculationInput(
        type: CalculationType.simple,
        valueSI: 0.0,
      );
    }
  }
  
  /// Получить единицу измерения для типа расчета
  String _getUnitForType(CalculationType type) {
    switch (type) {
      case CalculationType.simple:
        return '';
      case CalculationType.pipeVolume:
        return 'm³';
      case CalculationType.pipeBend:
        return 'm';
      case CalculationType.flowVelocity:
        return 'm/s';
      case CalculationType.reynolds:
        return '';
      case CalculationType.pressureLoss:
        return 'Pa';
      case CalculationType.hydraulics:
        return 'Pa';
      case CalculationType.special:
        return '';
    }
  }
  
  /// Получить имя Intent для Audit Trail
  String _intentName(Intent intent) {
    return intent.runtimeType.toString();
  }
  
  /// Получить данные Intent для Audit Trail
  Map<String, dynamic> _intentData(Intent intent) {
    switch (intent) {
      case DigitIntent(digit: final d):
        return {'digit': d};
      case AddFunctionIntent(function: final f):
        return {'function': f};
      case ChangeInputUnitIntent(unit: final u):
        return {'unit': u};
      case ChangePipeIntent(pipeId: final p):
        return {'pipeId': p};
      case ChangeFittingIntent(fittingId: final f):
        return {'fittingId': f};
      default:
        return {};
    }
  }
  
  /// Получить имя Effect для Audit Trail
  String _effectName(Effect effect) {
    return effect.runtimeType.toString();
  }
  
  /// Получить данные Effect для Audit Trail
  Map<String, dynamic> _effectData(Effect effect) {
    switch (effect) {
      case UpdateDisplayEffect(display: final d):
        return {'display': d};
      case ShowErrorEffect(error: final e):
        return {'error': e};
      case NavigateEffect(route: final r):
        return {'route': r};
      default:
        return {};
    }
  }
  
  
  /// Получить имя состояния для Audit Trail
  String _stateName(WMState state) {
    return state.name;
  }
  
  /// Получить текущее значение основного дисплея
  double? get mainValue {
    if (display.mainUpdateHistory.isEmpty) {
      return null;
    }
    return display.mainUpdateHistory.last.value;
  }
  
  /// Получить текущую единицу измерения
  String get unit {
    if (display.mainUpdateHistory.isEmpty) {
      return '';
    }
    return display.mainUpdateHistory.last.unit;
  }
  
  /// Получить текущее выражение
  String get expression => expressionService.currentExpression;
  
  /// Получить текущее состояние FSM
  WMState get currentState => _currentState;
  
  /// Получить текущее значение Run
  double? get storedRun => _storedRun;
  
  /// Получить текущее значение Offset
  double? get storedOffset => _storedOffset;
  
  /// Получить текущее значение Travel
  double? get storedTravel => _storedTravel;
  
  /// Получить текущее значение Angle
  double? get storedAngle => _storedAngle;
  
  /// Получить текущий материал трубы
  String? get currentPipeMaterial => _currentPipeMaterial;
  
  /// Получить текущий размер трубы
  double? get currentPipeSize => _currentPipeSize;
  
  /// Получить текущую спецификацию трубы
  PipeSpec? get currentPipeSpec => _currentPipeSpec;
  
  /// Проверить, активен ли режим конвертации
  bool get isConversionMode => _isConversionMode;
  
  /// Сбросить хелпер (для нового теста)
  void reset() {
    engine.reset();
    display.reset();
    audit.clear();
    _currentState = WMState.idle;
    _effectHistory.clear();
    expressionService.clearExpression();
    _isConversionMode = false;
    _resetPipeValues();
    _currentPipeMaterial = null;
    _currentPipeSize = null;
    _currentPipeSpec = null;
  }
  
  /// Воспроизвести события из Audit Trail (deterministic replay)
  /// 
  /// Создает новый ReplayEngine и воспроизводит все события из текущего Audit Trail.
  /// Возвращает ReplayContext с финальным состоянием.
  /// 
  /// Использование:
  /// ```dart
  /// final t = CalculatorTestHarness();
  /// t.press(Intent.digit('2'));
  /// t.press(Intent.addFunction('+'));
  /// t.press(Intent.digit('3'));
  /// t.press(Intent.equals());
  /// 
  /// // Сохраняем Audit Trail
  /// final savedTrail = t.audit;
  /// 
  /// // Создаем новый хелпер и воспроизводим
  /// final t2 = CalculatorTestHarness();
  /// final replayCtx = t2.replay(savedTrail);
  /// 
  /// // Проверяем, что состояние идентично
  /// expect(replayCtx.currentState, equals(t.currentState));
  /// ```
  ReplayContext replay(AuditTrail trail) {
    final replayEngine = ReplayEngine(trail);
    final initialCtx = ReplayContext.initial(auditTrail: trail);
    return replayEngine.replay(initial: initialCtx);
  }
  
  /// Воспроизвести события до указанного индекса (time-travel debugging)
  /// 
  /// Используется для отладки: можно остановиться на определенном событии
  /// и посмотреть состояние системы.
  /// 
  /// Использование:
  /// ```dart
  /// final t = CalculatorTestHarness();
  /// // ... выполняем действия ...
  /// 
  /// // Воспроизводим до события #5
  /// final ctx = t.replayUntil(t.audit, 5);
  /// print(ctx.currentState); // Состояние на событии #5
  /// ```
  ReplayContext replayUntil(AuditTrail trail, int eventIndex) {
    final replayEngine = ReplayEngine(trail);
    return replayEngine.replayUntil(eventIndex);
  }
  
  /// Создать снимок состояния на определенном событии
  /// 
  /// Используется для time-travel debugging.
  /// 
  /// Использование:
  /// ```dart
  /// final t = CalculatorTestHarness();
  /// // ... выполняем действия ...
  /// 
  /// // Снимок на событии #3
  /// final snapshot = t.snapshotAt(t.audit, 3);
  /// print(snapshot.state); // Состояние на событии #3
  /// ```
  ReplaySnapshot snapshotAt(AuditTrail trail, int eventIndex) {
    final replayEngine = ReplayEngine(trail);
    return replayEngine.snapshotAt(eventIndex);
  }
  
  /// Проверить причинность события
  /// 
  /// Проверяет, что событие имеет правильную причину согласно контракту.
  bool verifyCausality(AuditEvent event) {
    final replayEngine = ReplayEngine(audit);
    return replayEngine.verifyCausality(event);
  }
}

