import 'package:calc/features/calculator/domain/entities/properties_button_entity.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/calculator_state.dart';
import 'package:flutter/foundation.dart';

/// Обработчик составных единиц измерения (Feet/Inch с дробями)
///
/// Обрабатывает работу с составными единицами:
/// - Обработка кнопки Feet
/// - Обработка кнопки Inch
/// - Создание составных единиц
/// - Ввод дробей
/// - Конвертация между Feet и Inch
class CalculatorCompositeUnitsHandler {
  /// Обработка нажатия кнопки с составными единицами
  ///
  /// Определяет, является ли кнопка Feet или Inch, и обрабатывает её.
  /// Возвращает true, если кнопка была обработана как составная единица.
  bool handleButton(PropertiesButtonEntity button, CalculatorState state) {
    final mainText = button.mainText;
    final secondText = button.secondText;
    final isConversionMode = state.isConversionMode.value;

    // В режиме конвертации обрабатываем как конвертацию единиц (будет обработано в UnitHandler)
    if (isConversionMode) {
      return false;
    }

    // Обработка кнопки Feet
    if (secondText == 'Feet' || mainText == 'Feet') {
      return handleFeet(state);
    }

    // Обработка кнопки Inch
    if (secondText == 'Inch' || mainText == 'Inch') {
      return handleInch(state);
    }

    return false;
  }

  /// Обработка кнопки Feet
  bool handleFeet(CalculatorState state) {
    final compositeUnits = state.compositeUnitsService;
    final expression = state.expression.value;

    // Получаем текущее значение из выражения или результата
    double currentValue = 0.0;
    bool hasValue = false;

    try {
      if (expression.isNotEmpty) {
        currentValue = state.getCurrentNumericInput();
        hasValue = true;
      } else if (state.result.value != '0' && state.result.value != (state.l10n?.calculatorError ?? 'Error')) {
        currentValue = double.parse(
          state.result.value.replaceAll('°', '').replaceAll(state.l10n?.calculatorError ?? 'Error', '0'),
        );
        hasValue = true;
      }
    } catch (e) {
      debugPrint('Ошибка получения значения для Feet: $e');
    }

    final hasOperator = expression.contains(RegExp(r'[+\-*/×÷]'));

    // Если есть оператор, это составные единицы
    if (hasOperator && hasValue) {
      // Сохраняем выражение для вычислений, но очищаем его для отображения
      // Это позволит пользователю вводить новое значение для Inch
      compositeUnits.handleFeetConversion(
        currentValue,
        expression,
        hasOperator,
      );
      // Сохраняем выражение для вычислений
      state.savedExpressionForCalculation = expression;
      // Очищаем expression для отображения, чтобы пользователь мог вводить новое значение
      state.expression.value = '';
      debugPrint(
        'Feet после оператора: используем значение $currentValue, выражение сохранено: "${state.savedExpressionForCalculation}"',
      );
      state.updateDisplay();
      return true;
    } else if (hasValue) {
      // Есть значение - устанавливаем единицу измерения Feet и режим ожидания Inch
      compositeUnits.handleFeetConversion(currentValue, expression, false);
      state.result.value = state.formatResult(currentValue);
      state.currentUnit.value = 'Feet';
      // Очищаем выражение и внутреннее состояние expressionService
      // Это важно, чтобы следующая введенная цифра начинала новое число для дюймов
      state.expression.value = '';
      state.expressionService.clearExpression();
      state.updateDisplay();
      return true;
    } else {
      // Нет значения - просто устанавливаем режим ожидания ввода футов
      // Это позволяет ввести значение после нажатия Feet
      compositeUnits.handleFeetInput();
      state.updateDisplay();
      return true;
    }
  }

  /// Обработка кнопки Inch
  bool handleInch(CalculatorState state) {
    final compositeUnits = state.compositeUnitsService;
    final expression = state.expression.value;

    // ПРИОРИТЕТ: Если НЕ ожидаем вторую единицу (waitingForSecondUnit = false),
    // это простая установка единицы измерения, а не создание составных единиц
    if (!compositeUnits.waitingForSecondUnit) {
      // Обычный случай - просто устанавливаем единицу измерения Inch (без конвертации)
      final currentValue = state.getCurrentNumericInput();
      state.result.value = state.formatResult(currentValue);
      state.currentUnit.value = 'Inch';
      // ВАЖНО: Сбрасываем составные единицы перед установкой простой единицы
      compositeUnits.reset();
      // Очищаем только выражение, не вызываем clearExpression(), чтобы не сбросить result.value
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    // Если ожидаем вторую единицу (Inch после Feet) - создаем составные единицы
    if (compositeUnits.waitingForSecondUnit) {
      // Проверяем, есть ли новое значение в expression (пользователь ввел новое число)
      if (expression.isNotEmpty) {
        return _handleInchWithExpression(state);
      } else {
        return _handleInchWithoutExpression(state);
      }
    }

    return false;
  }

  /// Обработка Inch при наличии выражения
  bool _handleInchWithExpression(CalculatorState state) {
    final compositeUnits = state.compositeUnitsService;
    final expression = state.expression.value;

    // Пользователь ввел новое значение - создаем составные единицы
    // Значение из expression будет использовано как дюймы
    double currentValue;
    try {
      // Проверяем, содержит ли expression составные единицы и новое значение
      final compositeUnitsRegex = RegExp(
        r"(\d+)'\s+(\d+(?:\.\d+)?)(?:\s+(\d+)/(\d+))?",
      );
      final hasCompositeUnits = compositeUnitsRegex.hasMatch(expression);

      if (hasCompositeUnits) {
        // Если есть составные единицы, извлекаем новое значение после них
        final match = compositeUnitsRegex.firstMatch(expression);
        if (match != null) {
          final afterComposite = expression.substring(match.end).trim();
          if (afterComposite.isNotEmpty &&
              !afterComposite.startsWith(RegExp(r'[+\-*/×÷]'))) {
            // Есть новое значение после составных единиц - извлекаем его
            final newValue = afterComposite
                .replaceAll(RegExp(r'\s+'), '')
                .replaceAll("'", '')
                .replaceAll('"', '');
            if (newValue.isNotEmpty && RegExp(r'^\d').hasMatch(newValue)) {
              final numberMatch = RegExp(
                r'^(\d+(?:\.\d+)?)',
              ).firstMatch(newValue);
              if (numberMatch != null) {
                currentValue = double.parse(numberMatch.group(1)!);
                debugPrint(
                  'Используем новое значение после составных единиц для Inch: $currentValue',
                );
              } else {
                currentValue = state.getCurrentNumericInput();
              }
            } else {
              currentValue = state.getCurrentNumericInput();
            }
          } else {
            // Нет нового значения после составных единиц - используем стандартный метод
            currentValue = state.getCurrentNumericInput();
          }
        } else {
          // Не удалось найти составные единицы - используем стандартный метод
          currentValue = state.getCurrentNumericInput();
        }
      } else {
        // Нет составных единиц - парсим значение напрямую из expression
        currentValue = double.parse(expression);
        debugPrint('Используем значение из expression для Inch: $currentValue');
      }
    } catch (e) {
      debugPrint('Ошибка парсинга expression для Inch: $e');
      // Если не удалось распарсить, используем стандартный метод
      currentValue = state.getCurrentNumericInput();
    }

    compositeUnits.handleInchConversion(currentValue, true);

    // Если есть сохраненное выражение, восстанавливаем его и добавляем новые составные единицы
    if (state.savedExpressionForCalculation.isNotEmpty) {
      // Формируем строку для новых составных единиц
      final feet = compositeUnits.feetValue.toInt();
      final inches = compositeUnits.inchValue;
      String compositeStr = '';
      if (feet > 0) {
        compositeStr = "$feet'";
      }
      if (inches > 0) {
        if (compositeStr.isNotEmpty) {
          compositeStr += ' ';
        }
        compositeStr += inches.toInt().toString();
      }
      // Восстанавливаем выражение с новыми составными единицами
      state.expression.value =
          state.savedExpressionForCalculation + ' ' + compositeStr;
      state.savedExpressionForCalculation = ''; // Очищаем сохраненное выражение
      debugPrint(
        'Inch после оператора: восстановлено выражение с новыми составными единицами: "${state.expression.value}"',
      );
    } else {
      // Проверяем, есть ли в выражении оператор
      final currentExpression = expression;
      bool hasOperator = false;
      if (currentExpression.isNotEmpty) {
        final lastChar = currentExpression[currentExpression.length - 1];
        hasOperator =
            state.expressionService.isMathOperator(lastChar) ||
            lastChar == '÷' ||
            lastChar == '/' ||
            lastChar == '+' ||
            lastChar == '-' ||
            lastChar == '*';
      }

      if (hasOperator) {
        // Если есть оператор, не очищаем выражение - оно нужно для вычисления
        // Просто очищаем result
        state.result.value = '0';
      } else {
        // Если оператора нет, очищаем все
        state.clearExpression();
        state.expression.value = '';
        state.result.value = '0';
      }
    }

    // Очищаем currentUnit, чтобы leftUnitDisplay и rightUnitDisplay могли отображаться
    state.currentUnit.value = '';
    // После создания составных единиц автоматически включается режим ввода дроби
    // Следующее введенное значение будет числителем дроби
    state.updateDisplay();
    return true;
  }

  /// Обработка Inch без выражения
  bool _handleInchWithoutExpression(CalculatorState state) {
    final compositeUnits = state.compositeUnitsService;

    // Expression пустое - проверяем, есть ли значение в result
    // Если есть значение в result (например, после нажатия Feet и ввода числа),
    // используем его как дюймы для составных единиц
    if (state.result.value != '0' && state.result.value != 'Ошибка') {
      try {
        final resultValue = double.parse(
          state.result.value.replaceAll('°', '').replaceAll(state.l10n?.calculatorError ?? 'Error', '0'),
        );
        if (resultValue > 0) {
          // Используем значение из result как дюймы
          compositeUnits.handleInchConversion(resultValue, true);
          state.result.value = '0';
          // Очищаем currentUnit, чтобы leftUnitDisplay и rightUnitDisplay могли отображаться
          state.currentUnit.value = '';
          state.updateDisplay();
          return true;
        }
      } catch (e) {
        debugPrint('Ошибка парсинга result для Inch: $e');
      }
    }

    // Если нет значения ни в expression, ни в result - это простая конвертация Feet → Inches
    // Конвертируем футы в дюймы
    final feetValue = compositeUnits.feetValue;
    if (feetValue > 0) {
      final inchesValue = compositeUnits.feetToInches(feetValue);
      state.result.value = state.formatResult(inchesValue);
      state.currentUnit.value = 'Inch';
      // Сбрасываем режим составных единиц
      compositeUnits.reset();
      state.clearExpression();
      state.expression.value = '';
      state.updateDisplay();
      return true;
    }

    return false;
  }
}
