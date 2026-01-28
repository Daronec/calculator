import 'package:calc/features/app/domain/entities/measurement_system.dart';
import 'package:calc/features/app/domain/services/measurement_settings_service.dart';
import 'package:calc/features/calculator/domain/entities/properties_button_entity.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/services/calculator_measurement_helper.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:calc/persistence/storage/measurement_settings_storage.dart';
import 'package:flutter/foundation.dart';

/// Универсальный обработчик единиц измерения
/// 
/// Обрабатывает установку и конвертацию единиц измерения.
/// Поддерживает работу с любыми единицами измерения через UnitConversionService.
/// Использует MeasurementSettingsService для выбора единиц на основе сохраненной системы.
class CalculatorUnitHandler {
  final IUnitConversionService _unitConversionService;
  final ICalculatorExpressionService _expressionService;
  final MeasurementSettingsService _measurementSettingsService;
  
  // Кеш для текущей системы единиц измерения
  MeasurementSystem? _cachedMeasurementSystem;

  /// Карта нормализации названий единиц
  /// 
  /// Приводит различные варианты названий единиц к стандартному формату
  /// для использования в UnitConversionService
  static const Map<String, String> _unitMap = {
    // Длина
    'mm': 'mm',
    'm': 'm',
    'cm': 'cm',
    'km': 'km',
    'ft': 'feet',
    'feet': 'feet',
    'in': 'inch',
    'inch': 'inch',
    'yard': 'yard',
    // Поток
    'gpm': 'gpm',
    'cfm': 'cfm',
    'l/s': 'l/s',
    'cfs': 'cfs',
    // Температура
    '°c': 'celsius',
    '°f': 'fahrenheit',
    'c': 'celsius',
    'f': 'fahrenheit',
    // Масса
    'lb': 'pound',
    'lbs': 'pound',
    'pound': 'pound',
    'kg': 'kg',
    'g': 'gram',
    'gram': 'gram',
    // Объем
    'gallons': 'gallon',
    'gallon': 'gallon',
    'liters': 'liter',
    'litres': 'liter',
    'liter': 'liter',
  };

  CalculatorUnitHandler({
    required IUnitConversionService unitConversionService,
    required ICalculatorExpressionService expressionService,
    MeasurementSettingsService? measurementSettingsService,
  })  : _unitConversionService = unitConversionService,
        _expressionService = expressionService,
        _measurementSettingsService = measurementSettingsService ??
            MeasurementSettingsService(MeasurementSettingsStorage()) {
    // Загружаем систему единиц измерения при инициализации
    _loadMeasurementSystem();
  }

  /// Загружает текущую систему единиц измерения
  Future<void> _loadMeasurementSystem() async {
    try {
      _cachedMeasurementSystem =
          await _measurementSettingsService.getCurrentMeasurementSystem();
    } catch (e) {
      debugPrint('Ошибка загрузки системы единиц измерения: $e');
      _cachedMeasurementSystem = MeasurementSystem.metric; // По умолчанию метрическая
    }
  }

  /// Обновляет кеш системы единиц измерения
  /// 
  /// Вызывается при изменении системы единиц измерения в настройках.
  Future<void> refreshMeasurementSystem() async {
    await _loadMeasurementSystem();
  }

  /// Определение единицы измерения из кнопки
  /// 
  /// Проверяет mainText и secondText на наличие единицы измерения.
  /// В режиме конвертации приоритет отдается secondText.
  /// 
  /// Возвращает нормализованное название единицы или null, если единица не найдена.
  String? detectUnit(
    String mainText,
    String secondText,
    bool isConversionMode,
  ) {
    String? targetUnit;

    // В режиме конвертации сначала проверяем secondText
    if (isConversionMode && secondText.isNotEmpty && secondText != ' ') {
      final normalizedSecondText = _normalizeUnit(secondText);
      if (_unitConversionService.isUnitSupported(normalizedSecondText)) {
        targetUnit = normalizedSecondText;
        return targetUnit;
      }
    }

    // Если не нашли в secondText (или не в режиме конвертации),
    // проверяем mainText (но только если это не цифра)
    if (!_expressionService.isDigit(mainText)) {
      final normalizedMainText = _normalizeUnit(mainText);
      if (_unitConversionService.isUnitSupported(normalizedMainText)) {
        targetUnit = normalizedMainText;
      }
    }

    return targetUnit;
  }

  /// Нормализация названия единицы
  /// 
  /// Приводит название единицы к стандартному формату для использования
  /// в UnitConversionService
  String _normalizeUnit(String unit) {
    final lowerUnit = unit.toLowerCase();
    return _unitMap[lowerUnit] ?? lowerUnit;
  }

  /// Обработка нажатия кнопки с единицей измерения
  /// 
  /// Определяет, является ли кнопка единицей измерения, и обрабатывает её:
  /// - Установка единицы (если не в режиме конвертации)
  /// - Конвертация единиц (если в режиме конвертации и есть исходная единица)
  /// 
  /// Возвращает true, если кнопка была обработана как единица измерения.
  bool handleUnitButton(PropertiesButtonEntity button, CalculatorState state) {
    final mainText = button.mainText;
    final secondText = button.secondText;
    final isConversionMode = state.isConversionMode.value;

    debugPrint(
      'handleUnitButton: mainText="$mainText", secondText="$secondText", isConversionMode=$isConversionMode',
    );

    // Специальная обработка для Conv / (конвертация в базовую единицу)
    if (isConversionMode && mainText == '/' && secondText == 'kg') {
      return _handleConvertToBaseUnitForCurrentUnit(state);
    }

    // Определяем единицу измерения
    final targetUnit = detectUnit(mainText, secondText, isConversionMode);
    debugPrint('handleUnitButton: targetUnit=$targetUnit');
    if (targetUnit == null) {
      return false;
    }

    // Проверяем, что это действительно единица измерения
    // (не цифра с единицей в secondText, если мы не в режиме конвертации)
    final isUnitInConversionMode = isConversionMode &&
        secondText.isNotEmpty &&
        secondText != ' ' &&
        _unitConversionService.isUnitSupported(_normalizeUnit(secondText));

    if (!isUnitInConversionMode && _expressionService.isDigit(mainText)) {
      // Если mainText - это цифра, а мы не в режиме конвертации,
      // не обрабатываем как единицу измерения
      return false;
    }

    // Обрабатываем единицу измерения
    if (isConversionMode) {
      return _handleUnitInConversionMode(targetUnit, state);
    } else {
      return _handleUnitSet(targetUnit, state);
    }
  }

  /// Установка единицы измерения (без конвертации)
  /// 
  /// Устанавливает единицу измерения для текущего значения.
  /// Используется, когда пользователь нажимает кнопку с единицей
  /// без режима конвертации.
  bool _handleUnitSet(String unit, CalculatorState state) {
    try {
      // Получаем текущее значение
      double currentValue;
      if (state.expression.value.isNotEmpty) {
        currentValue = state.getCurrentNumericInput();
      } else {
        final errorText = state.l10n?.calculatorError ?? 'Error';
        final resultValue = state.result.value
            .replaceAll('°', '')
            .replaceAll(errorText, '0')
            .trim();
        if (resultValue.isEmpty) {
          return false;
        }
        currentValue = double.parse(resultValue);
      }

      // Устанавливаем единицу измерения
      state.result.value = state.formatResult(currentValue);
      state.currentUnit.value = unit;
      state.compositeUnitsService.reset();
      // Очищаем только выражение, не вызываем clearExpression(), чтобы не сбросить result.value
      state.expression.value = '';

      // Если был включен режим конвертации, выключаем его
      if (state.isConversionMode.value) {
        state.isConversionMode.value = false;
      }

      state.updateDisplay();
      debugPrint('Установка единицы: $currentValue $unit');
      return true;
    } catch (e) {
      debugPrint('Ошибка установки единицы: $e');
      return false;
    }
  }

  /// Обработка единицы измерения в режиме конвертации
  /// 
  /// Выполняет конвертацию между единицами измерения или устанавливает
  /// целевую единицу, если исходная единица не установлена.
  /// 
  /// Если targetUnit является базовой единицей для выбранной системы (например, "kg" для метрической),
  /// выполняется конвертация в базовую единицу.
  bool _handleUnitInConversionMode(String targetUnit, CalculatorState state) {
    try {
      final fromUnit = state.currentUnit.value.toLowerCase();
      final normalizedFromUnit = _normalizeUnit(fromUnit);

      debugPrint(
        'Конвертация: fromUnit="$fromUnit", normalizedFromUnit="$normalizedFromUnit", targetUnit="$targetUnit"',
      );
      debugPrint(
        'Состояние: expression="${state.expression.value}", result="${state.result.value}"',
      );

      // Если исходная единица не установлена, просто устанавливаем целевую единицу
      if (fromUnit.isEmpty || !_unitConversionService.isUnitSupported(normalizedFromUnit)) {
        debugPrint(
          'Исходная единица не установлена или не поддерживается, устанавливаем целевую единицу',
        );
        return _handleUnitSet(targetUnit, state);
      }

      // Проверяем, является ли targetUnit базовой единицей для выбранной системы
      // Если да, конвертируем в базовую единицу для этой системы
      final measurementSystem = _cachedMeasurementSystem ?? MeasurementSystem.metric;
      final baseUnit = CalculatorMeasurementHelper.getBaseUnitForUnit(
        normalizedFromUnit,
        measurementSystem,
      );

      // Если targetUnit совпадает с базовой единицей для выбранной системы,
      // выполняем конвертацию в базовую единицу
      if (baseUnit != null && _normalizeUnit(targetUnit) == baseUnit.toLowerCase()) {
        debugPrint(
          'Конвертация в базовую единицу для системы ${measurementSystem.name}: $baseUnit',
        );
        return _handleConvertToBaseUnit(normalizedFromUnit, baseUnit, state);
      }

      // Исходная единица установлена - выполняем конвертацию
      double valueToConvert;
      if (state.expression.value.isNotEmpty) {
        valueToConvert = state.getCurrentNumericInput();
        debugPrint('Значение для конвертации из expression: $valueToConvert');
      } else {
        // Проверяем, что result.value является числом перед парсингом
        final errorText = state.l10n?.calculatorError ?? 'Error';
        final resultValue = state.result.value
            .replaceAll('°', '')
            .replaceAll(errorText, '')
            .trim();

        debugPrint('Значение из result: "$resultValue"');

        // Проверяем, является ли значение числом
        if (resultValue.isEmpty ||
            !RegExp(r'^-?\d+\.?\d*$').hasMatch(resultValue)) {
          // Если result.value не является числом (например, "Long Radius (LR)"),
          // не пытаемся конвертировать
          debugPrint(
            'Текущее значение "$resultValue" не является числом, пропускаем конвертацию',
          );
          return false;
        }
        valueToConvert = double.parse(resultValue);
        debugPrint('Значение для конвертации из result: $valueToConvert');
      }

      // Нормализуем исходную единицу
      final normalizedFrom = _normalizeUnit(normalizedFromUnit);

      // Проверяем, поддерживается ли конвертация
      if (!_unitConversionService.isUnitSupported(normalizedFrom)) {
        return false;
      }

      // Выполняем конвертацию
      final convertedValue =
          _unitConversionService.convert(valueToConvert, normalizedFrom, targetUnit);

      // Устанавливаем результат конвертации
      state.compositeUnitsService.reset();
      state.result.value = state.formatResult(convertedValue);
      state.currentUnit.value = targetUnit;
      state.expression.value = '';

      // После конвертации режим конвертации автоматически выключается
      state.isConversionMode.value = false;
      state.updateDisplay();

      debugPrint(
        'Конвертация: $valueToConvert $normalizedFrom = $convertedValue $targetUnit',
      );
      return true;
    } catch (e) {
      debugPrint('Ошибка конвертации единиц: $e');
      return false;
    }
  }

  /// Конвертация в базовую единицу для текущей единицы измерения
  /// 
  /// Конвертирует значение из установленной единицы в базовую единицу
  /// для выбранной системы измерения (метрическая, имперская, английская).
  /// Вызывается при нажатии Conv /.
  bool _handleConvertToBaseUnitForCurrentUnit(CalculatorState state) {
    try {
      final fromUnit = state.currentUnit.value.toLowerCase();
      final normalizedFromUnit = _normalizeUnit(fromUnit);

      if (fromUnit.isEmpty || !_unitConversionService.isUnitSupported(normalizedFromUnit)) {
        debugPrint('Конвертация в базовую единицу: исходная единица не установлена');
        return false;
      }

      final measurementSystem = _cachedMeasurementSystem ?? MeasurementSystem.metric;
      final baseUnit = CalculatorMeasurementHelper.getBaseUnitForUnit(
        normalizedFromUnit,
        measurementSystem,
      );

      if (baseUnit == null) {
        debugPrint('Конвертация в базовую единицу: не удалось определить базовую единицу');
        return false;
      }

      debugPrint(
        'Конвертация в базовую единицу: $normalizedFromUnit -> $baseUnit (система: ${measurementSystem.name})',
      );

      return _handleConvertToBaseUnit(normalizedFromUnit, baseUnit, state);
    } catch (e) {
      debugPrint('Ошибка конвертации в базовую единицу: $e');
      return false;
    }
  }

  /// Конвертация в базовую единицу для выбранной системы измерения
  /// 
  /// Конвертирует значение из установленной единицы в базовую единицу
  /// для выбранной системы измерения (метрическая, имперская, английская).
  bool _handleConvertToBaseUnit(
    String fromUnit,
    String baseUnit,
    CalculatorState state,
  ) {
    try {
      // Получаем значение для конвертации
      double valueToConvert;
      if (state.expression.value.isNotEmpty) {
        valueToConvert = state.getCurrentNumericInput();
      } else {
        final errorText = state.l10n?.calculatorError ?? 'Error';
        final resultValue = state.result.value
            .replaceAll('°', '')
            .replaceAll(errorText, '')
            .trim();

        if (resultValue.isEmpty ||
            !RegExp(r'^-?\d+\.?\d*$').hasMatch(resultValue)) {
          return false;
        }
        valueToConvert = double.parse(resultValue);
      }

      // Выполняем конвертацию в базовую единицу
      final convertedValue =
          _unitConversionService.convert(valueToConvert, fromUnit, baseUnit);

      // Устанавливаем результат конвертации
      state.compositeUnitsService.reset();
      state.result.value = state.formatResult(convertedValue);
      state.currentUnit.value = baseUnit;
      state.expression.value = '';

      // После конвертации режим конвертации автоматически выключается
      state.isConversionMode.value = false;
      state.updateDisplay();

      debugPrint(
        'Конвертация в базовую единицу: $valueToConvert $fromUnit = $convertedValue $baseUnit',
      );
      return true;
    } catch (e) {
      debugPrint('Ошибка конвертации в базовую единицу: $e');
      return false;
    }
  }
}

