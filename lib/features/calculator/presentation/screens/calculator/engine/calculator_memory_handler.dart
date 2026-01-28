import 'package:calc/features/calculator/domain/entities/properties_button_entity.dart';
import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:flutter/foundation.dart';

/// Обработчик операций с памятью калькулятора
/// 
/// Обрабатывает все операции с памятью:
/// - Store (сохранение в память)
/// - Rcl (извлечение из памяти)
/// - M+ (добавление к памяти)
/// - M- (вычитание из памяти)
/// - MC (очистка памяти)
/// - Cost (стоимость единицы и общая стоимость)
class CalculatorMemoryHandler {
  final ICalculatorMemoryService _memoryService;

  CalculatorMemoryHandler({
    required ICalculatorMemoryService memoryService,
  }) : _memoryService = memoryService;

  /// Обработка нажатия кнопки памяти
  /// 
  /// Определяет тип операции с памятью и вызывает соответствующий обработчик.
  /// Возвращает true, если кнопка была обработана как операция с памятью.
  bool handleButton(PropertiesButtonEntity button, CalculatorState state) {
    final mainText = button.mainText;
    final secondText = button.secondText;
    final isConversionMode = state.isConversionMode.value;

    // Определяем эффективный текст кнопки для режима конвертации
    // В режиме конвертации используем secondText вместо mainText
    final effectiveMainText = isConversionMode &&
            secondText.isNotEmpty &&
            secondText != ' '
        ? secondText
        : mainText;

    // Обработка Store
    if (effectiveMainText == 'Store') {
      return handleStore(state);
    }

    // Обработка Rcl
    if (effectiveMainText == 'Rcl') {
      return handleRecall(state);
    }

    // Обработка MC
    if (effectiveMainText == 'MC') {
      return handleClearMemory(state);
    }

    // Обработка M+ и M-
    if (effectiveMainText == 'M+' || effectiveMainText == 'M-') {
      return handleAddSubtractMemory(effectiveMainText, state);
    }

    // Обработка Cost (Store + 0 и Conv + 0)
    if (mainText == '0' && secondText == 'Cost') {
      if (isConversionMode) {
        // Conv + 0: вычисление общей стоимости
        return handleCalculateCost(state);
      } else {
        // Store + 0: сохранение стоимости единицы
        return handleStoreCost(state);
      }
    }

    return false;
  }

  /// Сохранение значения в память (Store)
  bool handleStore(CalculatorState state) {
    try {
      // Получаем значение для сохранения
      double valueToStore;
      if (state.expression.value.isNotEmpty) {
        valueToStore = state.getCurrentNumericInput();
      } else {
        // Если выражение пустое, используем результат
        final resultValue = state.result.value
            .replaceAll('°', '')
            .replaceAll('Ошибка', '0');
        valueToStore = double.parse(resultValue);
      }

      // Store сохраняет значение в память (без метки)
      // Если после Store будет нажата кнопка 0, значение будет пересохранено как "Cost per unit"
      _memoryService.storeToMemory(valueToStore.toString(), '');
      
      // Устанавливаем флаг, что последней была нажата кнопка Store
      state.lastButtonWasStore = true;
      
      // Очищаем выражение и результат после сохранения
      state.clearExpression();
      state.expression.value = state.expressionService.currentExpression;
      state.result.value = state.expressionService.currentResult;
      
      // Обновляем индикатор памяти
      state.updateMemoryIndicator();
      state.updateDisplay();
      
      debugPrint('Сохранено в память: $valueToStore');
      return true;
    } catch (e) {
      debugPrint('Ошибка сохранения в память: $e');
      return false;
    }
  }

  /// Извлечение значения из памяти (Rcl)
  bool handleRecall(CalculatorState state) {
    final recalledValue = _memoryService.recallFromMemory();
    if (recalledValue != '0' || _memoryService.hasMemoryValue()) {
      state.expression.value = '';
      state.result.value = recalledValue;
      state.updateDisplay();
      debugPrint('Извлечено из памяти: $recalledValue');
      return true;
    }
    return false;
  }

  /// Очистка памяти (MC)
  bool handleClearMemory(CalculatorState state) {
    // Сохраняем значение памяти перед очисткой для проверки
    final memoryValueBeforeClear = _memoryService.memoryValue;
    _memoryService.clearMemory();
    
    // Если текущее значение на экране совпадает с сохраненным в памяти, очищаем его
    final currentResult =
        state.result.value.replaceAll('°', '').replaceAll('Ошибка', '0');
    if (memoryValueBeforeClear.isNotEmpty &&
        (currentResult == memoryValueBeforeClear ||
            state.expression.value == memoryValueBeforeClear)) {
      state.clearExpression();
      state.expression.value = '';
      state.result.value = '0';
    }
    
    // Обновляем индикатор памяти
    state.updateMemoryIndicator();
    state.updateDisplay();
    
    debugPrint('Память очищена');
    return true;
  }

  /// Добавление/вычитание из памяти (M+ / M-)
  bool handleAddSubtractMemory(String operation, CalculatorState state) {
    try {
      // Получаем текущее значение
      double currentValue;
      if (state.expression.value.isNotEmpty) {
        currentValue = state.getCurrentNumericInput();
      } else {
        // Если выражение пустое, используем результат
        final resultValue = state.result.value
            .replaceAll('°', '')
            .replaceAll('Ошибка', '0');
        currentValue = double.parse(resultValue);
      }

      // Выполняем операцию
      if (operation == 'M+') {
        _memoryService.addToMemory(currentValue);
      } else {
        _memoryService.subtractFromMemory(currentValue);
      }

      // Выходим из режима конвертации после операции с памятью
      if (state.isConversionMode.value) {
        state.isConversionMode.value = false;
      }

      // Очищаем выражение и результат после операции с памятью
      state.clearExpression();
      state.expression.value = state.expressionService.currentExpression;
      state.result.value = state.expressionService.currentResult;

      // Обновляем индикатор памяти (может появиться, если память была создана)
      state.updateMemoryIndicator();
      state.updateDisplay();
      
      debugPrint('$operation: значение $currentValue');
      return true;
    } catch (e) {
      debugPrint('Ошибка работы с памятью: $e');
      return false;
    }
  }

  /// Сохранение стоимости единицы (Store + 0)
  /// 
  /// Сохраняет стоимость единицы в память с меткой "Cost per unit".
  /// Работает только если перед этим была нажата кнопка Store.
  bool handleStoreCost(CalculatorState state) {
    // Проверяем, что перед этим была нажата кнопка Store
    if (!state.lastButtonWasStore || !_memoryService.hasMemoryValue()) {
      // Если это не Store + 0, не обрабатываем
      return false;
    }

    try {
      // Пересохраняем значение в памяти с меткой "Cost per unit"
      final costPerUnit = double.parse(_memoryService.memoryValue);
      _memoryService.storeToMemory(costPerUnit.toString(), 'Cost per unit');
      
      state.currentUnit.value = 'COST PER ${state.formatResult(costPerUnit)}';
      state.result.value = state.formatResult(costPerUnit);
      state.expression.value = '';
      state.clearExpression();
      
      // Обновляем индикатор памяти
      state.updateMemoryIndicator();
      state.updateDisplay();
      
      // Сбрасываем флаг после использования
      state.lastButtonWasStore = false;
      
      debugPrint('Store + 0: сохранена стоимость единицы: \$$costPerUnit');
      return true;
    } catch (e) {
      debugPrint('Ошибка сохранения стоимости единицы: $e');
      return false;
    }
  }

  /// Вычисление общей стоимости (Conv + 0)
  /// 
  /// Умножает текущее значение (количество) на сохраненную стоимость единицы.
  /// Согласно руководству Pipe Trades Pro:
  /// - Store + 0: сохраняет стоимость единицы (например, 3.21) с меткой "Cost per unit"
  /// - Conv + 0: вычисляет общую стоимость (TTL$), умножая количество на сохраненную стоимость единицы
  bool handleCalculateCost(CalculatorState state) {
    try {
      // Получаем текущее значение (количество)
      // В режиме конвертации после нажатия Conv выражение очищается,
      // поэтому нужно брать значение из result.value, а не из expression
      double quantity;
      if (state.expression.value.isNotEmpty) {
        // Если есть выражение, используем его
        quantity = state.getCurrentNumericInput();
        debugPrint('Cost: получено количество из выражения: $quantity');
      } else {
        // Если выражения нет, используем result.value (текущее отображаемое значение)
        final resultValue =
            state.result.value.replaceAll('°', '').replaceAll('Ошибка', '0');
        quantity = double.parse(resultValue);
        debugPrint(
          'Cost: получено количество из result.value: $quantity (result.value = ${state.result.value})',
        );
      }

      // Проверяем, есть ли в памяти сохраненная стоимость единицы
      // В Pipe Trades Pro: Store + 0 сохраняет стоимость единицы с меткой "Cost per unit"
      double costPerUnit = 1.0; // Стоимость единицы по умолчанию
      bool hasCostPerUnit = false;

      final memoryUnit = _memoryService.memoryUnit;
      if (memoryUnit == 'Cost per unit' &&
          _memoryService.memoryValue.isNotEmpty) {
        try {
          costPerUnit = double.parse(_memoryService.memoryValue);
          hasCostPerUnit = true;
          debugPrint('Cost: используется сохраненная стоимость единицы: \$$costPerUnit');
        } catch (e) {
          debugPrint('Ошибка парсинга сохраненной стоимости единицы: $e');
        }
      }

      if (!hasCostPerUnit) {
        state.setError('Сначала сохраните стоимость единицы через Store + 0'); // TODO: локализовать
        state.result.value = state.l10n?.calculatorError ?? 'Error';
        state.currentUnit.value = '';
        state.isConversionMode.value = false;
        state.updateDisplay();
        return true; // Возвращаем true, так как операция была обработана (с ошибкой)
      }

      // Вычисляем общую стоимость (TTL$)
      final totalCost = quantity * costPerUnit;
      final formattedCost = state.formatResult(totalCost);

      state.result.value = formattedCost;
      state.currentUnit.value = 'TTL\$ $formattedCost';
      state.expression.value = '';
      state.isConversionMode.value = false; // Отключаем режим конвертации после вычисления
      state.clearExpression();
      state.updateDisplay();

      debugPrint(
        'Cost: количество $quantity × стоимость единицы \$$costPerUnit = TTL\$ $formattedCost',
      );
      return true;
    } catch (e) {
        final errorText = state.l10n?.calculatorError ?? 'Error';
        state.result.value = errorText;
        state.setError('${state.l10n?.errorCostCalculation ?? 'Error calculating cost'}: $e');
      state.currentUnit.value = '';
      state.isConversionMode.value = false;
      state.updateDisplay();
      debugPrint('Ошибка вычисления стоимости: $e');
      return true; // Возвращаем true, так как операция была обработана (с ошибкой)
    }
  }
}

