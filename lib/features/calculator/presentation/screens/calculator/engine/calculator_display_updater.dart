import 'package:calc/features/calculator/domain/services/composite_units_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/display_state.dart';
import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:flutter/foundation.dart';

/// Обработчик обновления отображения калькулятора
class CalculatorDisplayUpdater {
  final ICompositeUnitsService _compositeUnitsService;
  final ICalculatorDisplayService _displayService;

  CalculatorDisplayUpdater({
    required ICompositeUnitsService compositeUnitsService,
    required ICalculatorDisplayService displayService,
  })  : _compositeUnitsService = compositeUnitsService,
        _displayService = displayService;

  /// Форматирование результата
  String formatResult(double value) {
    return _displayService.formatResult(value);
  }

  /// Обновление отображения
  /// 
  /// Возвращает DisplayState, описывающий РЕАЛЬНОЕ состояние дисплея.
  /// Это используется для логирования и отладки.
  DisplayState updateDisplay({
    required String expression,
    required String result,
    required InputMode inputMode,
    required bool isResultShown,
    required void Function(String) setDisplay,
    required void Function(String) setLeftUnitDisplay,
    required void Function(String) setRightUnitDisplay,
    required void Function(String) setOperatorBeforeComposite,
    required void Function() updateMemoryIndicator,
    required bool isConversionMode, // 🔥 КРИТИЧЕСКИ ВАЖНО: блокируем обновление expression в Conv
  }) {
    // 🔥 КРИТИЧЕСКИ ВАЖНО: В Conv-режиме display управляется ConversionController
    // Не обновляем display из expression
    if (isConversionMode) {
      return DisplayState.expression(expression); // Возвращаем текущее состояние без изменений
    }
    // Обновляем индикатор памяти
    updateMemoryIndicator();
    
    print('_updateDisplay: hasFeetInchInput=${_compositeUnitsService.hasFeetInchInput}, hasFractionInput=${_compositeUnitsService.hasFractionInput}, feetValue=${_compositeUnitsService.feetValue}, inchValue=${_compositeUnitsService.inchValue}, fractionNumerator=${_compositeUnitsService.fractionNumerator}, fractionDenominator=${_compositeUnitsService.fractionDenominator}');
    
    // 🔥 КРИТИЧЕСКИ ВАЖНО: DisplayPolicy УДАЛЁН
    // Теперь формат определяется ТОЛЬКО через DisplayResultKind в CalculatorDisplayService
    // Этот метод просто рендерит состояние на основе CompositeUnitsService
    
    // Определяем состояние дисплея напрямую (без DisplayPolicy)
    DisplayState displayState;
    
    // Проверяем, есть ли составные единицы (feetInch)
    if (_compositeUnitsService.hasFeetInchInput) {
      displayState = DisplayState.feetInch(
        feetValue: _compositeUnitsService.feetValue,
        inchValue: _compositeUnitsService.inchValue,
        fractionNumerator: _compositeUnitsService.fractionNumerator > 0 
            ? _compositeUnitsService.fractionNumerator 
            : null,
        fractionDenominator: _compositeUnitsService.fractionDenominator > 0 
            ? _compositeUnitsService.fractionDenominator 
            : null,
      );
    } else if (inputMode == InputMode.fraction && 
               _compositeUnitsService.hasFractionInput) {
      // Дробь
      displayState = DisplayState.fraction(
        numerator: _compositeUnitsService.fractionNumerator,
        denominator: _compositeUnitsService.fractionDenominator,
      );
    } else if (isResultShown) {
      // Результат
      displayState = DisplayState.result(result);
    } else {
      // Выражение
      displayState = DisplayState.expression(expression.isNotEmpty ? expression : result);
    }
    
    // Логируем реальное состояние дисплея
    _logDisplayState(displayState);
    
    // Рендерим состояние
    _render(
      displayState,
      expression: expression,
      result: result,
      setDisplay: setDisplay,
      setLeftUnitDisplay: setLeftUnitDisplay,
      setRightUnitDisplay: setRightUnitDisplay,
      setOperatorBeforeComposite: setOperatorBeforeComposite,
    );
    
    return displayState;
  }

  /// Рендеринг состояния дисплея
  /// 
  /// Простой и честный switch по DisplayState.
  /// Никаких if'ов, никаких hasFractionInput внутри.
  void _render(
    DisplayState state, {
    required String expression,
    required String result,
    required void Function(String) setDisplay,
    required void Function(String) setLeftUnitDisplay,
    required void Function(String) setRightUnitDisplay,
    required void Function(String) setOperatorBeforeComposite,
  }) {
    switch (state.kind) {
      case DisplayKind.fraction:
        // Дробь отображается через специальный UI компонент
        // Здесь мы просто устанавливаем текст для совместимости
        setDisplay('${state.numerator} / ${state.denominator}');
        setLeftUnitDisplay('');
        setRightUnitDisplay('');
        setOperatorBeforeComposite('');
        break;

      case DisplayKind.result:
      case DisplayKind.expression:
        setDisplay(state.text ?? '0');
        setLeftUnitDisplay('');
        setRightUnitDisplay('');
        setOperatorBeforeComposite('');
        break;

      case DisplayKind.feetInch:
        // FeetInch обрабатывается отдельно через существующую логику
        _renderFeetInch(
          expression: expression,
          result: result,
          setDisplay: setDisplay,
          setLeftUnitDisplay: setLeftUnitDisplay,
          setRightUnitDisplay: setRightUnitDisplay,
          setOperatorBeforeComposite: setOperatorBeforeComposite,
        );
        break;
    }
  }

  /// Рендеринг футов и дюймов (существующая логика)
  void _renderFeetInch({
    required String expression,
    required String result,
    required void Function(String) setDisplay,
    required void Function(String) setLeftUnitDisplay,
    required void Function(String) setRightUnitDisplay,
    required void Function(String) setOperatorBeforeComposite,
  }) {
    // Если мы в режиме составных единиц, показываем специальный формат
    if (_compositeUnitsService.hasFeetInchInput) {
      if (_compositeUnitsService.feetValue > 0 && 
          _compositeUnitsService.inchValue > 0 && 
          _compositeUnitsService.hasFractionInput) {
        // Показываем составные единицы с дробью
        if (_compositeUnitsService.fractionNumerator > 0 && 
            _compositeUnitsService.fractionDenominator > 0) {
          // Полная дробь
          setDisplay('${_compositeUnitsService.feetValue.toInt()} - ${formatResult(_compositeUnitsService.inchValue)} ${_compositeUnitsService.fractionNumerator.toInt()}/${_compositeUnitsService.fractionDenominator.toInt()}');
          print('_updateDisplay: показываем составные единицы с полной дробью: ${_compositeUnitsService.feetValue.toInt()} Feet - ${formatResult(_compositeUnitsService.inchValue)} Inch ${_compositeUnitsService.fractionNumerator.toInt()}/${_compositeUnitsService.fractionDenominator.toInt()}');
        } else if (_compositeUnitsService.fractionNumerator > 0) {
          // Частичная дробь (только числитель)
          setDisplay('${_compositeUnitsService.feetValue.toInt()} - ${formatResult(_compositeUnitsService.inchValue)} ${_compositeUnitsService.fractionNumerator.toInt()}/');
          print('_updateDisplay: показываем составные единицы с частичной дробью: ${_compositeUnitsService.feetValue.toInt()} Feet - ${formatResult(_compositeUnitsService.inchValue)} Inch ${_compositeUnitsService.fractionNumerator.toInt()}/');
        } else {
          // Без дроби
          setDisplay('${_compositeUnitsService.feetValue.toInt()} - ${formatResult(_compositeUnitsService.inchValue)}');
          print('_updateDisplay: показываем составные единицы без дроби: ${_compositeUnitsService.feetValue.toInt()} Feet - ${formatResult(_compositeUnitsService.inchValue)} Inch');
        }
        
        // Устанавливаем единицы измерения (ОБЯЗАТЕЛЬНО после установки display.value)
        setLeftUnitDisplay('Feet');
        setRightUnitDisplay('Inch');
        print('_updateDisplay: установлены единицы - leftUnitDisplay="Feet", rightUnitDisplay="Inch"');
        print('_updateDisplay завершен: feetValue=${_compositeUnitsService.feetValue}, inchValue=${_compositeUnitsService.inchValue}');
        
        // Создаем и логируем DisplayState
        final displayState = DisplayState.feetInch(
          feetValue: _compositeUnitsService.feetValue,
          inchValue: _compositeUnitsService.inchValue,
          fractionNumerator: _compositeUnitsService.fractionNumerator > 0 
              ? _compositeUnitsService.fractionNumerator 
              : null,
          fractionDenominator: _compositeUnitsService.fractionDenominator > 0 
              ? _compositeUnitsService.fractionDenominator 
              : null,
        );
        _logDisplayState(displayState);
        return;
      } else if (_compositeUnitsService.waitingForSecondUnit && 
                 _compositeUnitsService.feetValue > 0) {
        // Показываем ожидание второй единицы
        if (expression.isNotEmpty) {
          // Пользователь вводит новое значение - показываем "2 - 6" с дефисом
          final feetValue = _compositeUnitsService.feetValue.toInt();
          final inchValue = expression;
          setDisplay('$feetValue - $inchValue');
          // Показываем единицы измерения: Feet слева, Inch справа
          setLeftUnitDisplay('Feet');
          setRightUnitDisplay('Inch');
          print('_updateDisplay: показываем составные единицы "$feetValue - $inchValue" с единицами Feet и Inch');
          
          final displayState = DisplayState.feetInch(
            feetValue: _compositeUnitsService.feetValue,
            inchValue: double.tryParse(inchValue) ?? 0.0,
          );
          _logDisplayState(displayState);
          return;
        } else {
          // Нет нового значения - показываем только предыдущее значение с единицей
          setDisplay('${_compositeUnitsService.feetValue.toInt()}');
          setLeftUnitDisplay('Feet');
          setRightUnitDisplay('');
          print('_updateDisplay: показываем ожидание второй единицы: ${_compositeUnitsService.feetValue.toInt()} Feet');
          
          final displayState = DisplayState.feetInch(
            feetValue: _compositeUnitsService.feetValue,
            inchValue: 0.0,
          );
          _logDisplayState(displayState);
          return;
        }
      } else if (_compositeUnitsService.feetValue > 0 && 
                 _compositeUnitsService.inchValue == 0) {
        // Только футы без дюймов
        setDisplay('${_compositeUnitsService.feetValue.toInt()}');
        setLeftUnitDisplay('Feet');
        setRightUnitDisplay('');
        print('_updateDisplay: показываем только футы: ${_compositeUnitsService.feetValue.toInt()} Feet');
        
        final displayState = DisplayState.feetInch(
          feetValue: _compositeUnitsService.feetValue,
          inchValue: 0.0,
        );
        _logDisplayState(displayState);
        return;
      } else if (_compositeUnitsService.inchValue > 0 && 
                 _compositeUnitsService.feetValue == 0) {
        // Только дюймы без футов
        if (_compositeUnitsService.hasFractionInput && 
            _compositeUnitsService.fractionNumerator > 0) {
          if (_compositeUnitsService.fractionDenominator > 0) {
            // Полная дробь
            setDisplay('${formatResult(_compositeUnitsService.inchValue)} ${_compositeUnitsService.fractionNumerator.toInt()}/${_compositeUnitsService.fractionDenominator.toInt()}');
            
            final displayState = DisplayState.feetInch(
              feetValue: 0.0,
              inchValue: _compositeUnitsService.inchValue,
              fractionNumerator: _compositeUnitsService.fractionNumerator,
              fractionDenominator: _compositeUnitsService.fractionDenominator,
            );
            _logDisplayState(displayState);
            return;
          } else {
            // Частичная дробь
            setDisplay('${formatResult(_compositeUnitsService.inchValue)} ${_compositeUnitsService.fractionNumerator.toInt()}/');
            
            final displayState = DisplayState.feetInch(
              feetValue: 0.0,
              inchValue: _compositeUnitsService.inchValue,
              fractionNumerator: _compositeUnitsService.fractionNumerator,
            );
            _logDisplayState(displayState);
            return;
          }
        } else {
          setDisplay(formatResult(_compositeUnitsService.inchValue));
          
          final displayState = DisplayState.feetInch(
            feetValue: 0.0,
            inchValue: _compositeUnitsService.inchValue,
          );
          _logDisplayState(displayState);
          return;
        }
      } else {
        // Показываем выражение или результат
        if (_compositeUnitsService.feetValue > 0 && 
            _compositeUnitsService.inchValue > 0) {
          // У нас есть составные единицы - показываем только числа без символов ' и "
          if (expression.isNotEmpty) {
            // Убираем из выражения символы ' и " для отображения
            String cleanExpression = expression.replaceAll("'", '').replaceAll('"', '');
            setDisplay(cleanExpression);
          } else {
            setDisplay(result);
          }
          print('_updateDisplay: показываем выражение/результат: ${expression.isNotEmpty ? expression : result}, единицы уже установлены (feetValue=${_compositeUnitsService.feetValue}, inchValue=${_compositeUnitsService.inchValue})');
        } else if (expression.isNotEmpty) {
          // Проверяем, содержит ли выражение составные единицы (формат "2' 6" или "+2' 6" или "+2' 63")
          // Используем более гибкое регулярное выражение, которое находит составные единицы даже если после них есть дополнительные символы
          // Паттерн ищет: число + апостроф + пробел + число (опционально дробь) + любые дополнительные символы
          final compositeUnitsRegex = RegExp(r"(\d+)'\s+(\d+(?:\.\d+)?)(?:\s+(\d+)/(\d+))?");
          final hasCompositeUnitsInExpression = compositeUnitsRegex.hasMatch(expression);
          
          // Также проверяем, есть ли в выражении символ ' (апостроф), что указывает на составные единицы
          final hasApostrophe = expression.contains("'");
          
          // Извлекаем оператор перед составными единицами (если есть)
          String operatorBefore = '';
          String expressionWithoutOperator = expression;
          
          if (hasCompositeUnitsInExpression || hasApostrophe) {
            // Проверяем, есть ли оператор перед составными единицами
            // Ищем паттерн: оператор + пробелы + составные единицы (например, "+2' 6" или "+2' 63")
            final operatorBeforeCompositeMatch = RegExp(r"^([+\-*/×÷])\s*(\d+)'").firstMatch(expression);
            if (operatorBeforeCompositeMatch != null) {
              operatorBefore = operatorBeforeCompositeMatch.group(1)!;
              // Берем часть выражения начиная с составных единиц (без оператора)
              expressionWithoutOperator = expression.substring(operatorBeforeCompositeMatch.group(1)!.length).trim();
            }
          }
          
          // Парсим выражение для отображения
          // Если выражение содержит составные единицы, нужно правильно извлечь их для отображения
          String cleanExpression = expressionWithoutOperator.replaceAll("'", '').replaceAll('"', '');
          
          // Если выражение содержит составные единицы, извлекаем их для отображения
          if (hasCompositeUnitsInExpression || hasApostrophe) {
            final match = compositeUnitsRegex.firstMatch(expression);
            if (match != null) {
              final feet = match.group(1)!;
              final inches = match.group(2) ?? '';
              // Форматируем для отображения в формате "2 - 6"
              if (inches.isNotEmpty) {
                cleanExpression = '$feet - $inches';
                // Если после составных единиц есть дополнительные символы (второе значение), добавляем их
                final afterComposite = expression.substring(match.end).trim();
                if (afterComposite.isNotEmpty && !afterComposite.startsWith(RegExp(r'[+\-*/×÷]'))) {
                  // Это второе значение, добавляем его после первого значения
                  // Убираем из второго значения апострофы и кавычки, если есть
                  final cleanAfterComposite = afterComposite.replaceAll("'", '').replaceAll('"', '');
                  cleanExpression = '$cleanExpression $cleanAfterComposite';
                }
              } else {
                cleanExpression = feet;
              }
            } else if (hasApostrophe) {
              // Если есть апостроф, но регулярное выражение не нашло совпадение,
              // значит выражение может быть в формате "+2' 63" (где 63 - это продолжение второго числа)
              // Извлекаем первое значение до апострофа и все после него
              final apostropheIndex = expression.indexOf("'");
              if (apostropheIndex > 0) {
                final beforeApostrophe = expression.substring(0, apostropheIndex);
                final afterApostrophe = expression.substring(apostropheIndex + 1).trim();
                // Убираем оператор из начала, если есть
                final firstValue = beforeApostrophe.replaceAll(RegExp(r'^[+\-*/×÷]\s*'), '');
                // Парсим второе значение (может быть "6 3" или "63")
                final secondValueParts = afterApostrophe.split(RegExp(r'\s+'));
                if (secondValueParts.isNotEmpty) {
                  final secondValue = secondValueParts[0];
                  cleanExpression = '$firstValue - $secondValue';
                  // Если есть дополнительные части (например, "3" в "6 3"), добавляем их
                  if (secondValueParts.length > 1) {
                    cleanExpression = '$cleanExpression ${secondValueParts.sublist(1).join(' ')}';
                  }
                } else {
                  cleanExpression = firstValue;
                }
              }
            }
          }
          
          setDisplay(cleanExpression);
          
          // Устанавливаем оператор отдельно
          setOperatorBeforeComposite(operatorBefore);
          
          // Если выражение содержит составные единицы (даже частично), показываем единицы измерения
          if (hasCompositeUnitsInExpression || hasApostrophe) {
            // Если выражение содержит составные единицы, показываем единицы измерения
            setLeftUnitDisplay('Feet');
            setRightUnitDisplay('Inch');
            print('_updateDisplay: выражение содержит составные единицы, показываем единицы измерения, оператор: "$operatorBefore"');
          } else if (_compositeUnitsService.waitingForSecondUnit && 
                     _compositeUnitsService.feetValue > 0) {
            setLeftUnitDisplay('Feet');
            setRightUnitDisplay('');
            setOperatorBeforeComposite('');
          } else if (_compositeUnitsService.inchValue > 0) {
            setLeftUnitDisplay('');
            setRightUnitDisplay('Inch');
            setOperatorBeforeComposite('');
          } else {
            setLeftUnitDisplay('');
            setRightUnitDisplay('');
            setOperatorBeforeComposite('');
          }
          print('_updateDisplay: показываем выражение: $expression');
          
          // Создаем и логируем DisplayState для выражения
          final displayState = DisplayState.expression(expression);
          _logDisplayState(displayState);
          return;
        } else {
          // Показываем результат
          if (_compositeUnitsService.feetValue > 0 && 
              _compositeUnitsService.inchValue > 0) {
            // У нас есть составные единицы - не перезаписываем единицы, они уже установлены выше
            setDisplay(result);
            print('_updateDisplay: показываем результат: $result, единицы уже установлены (feetValue=${_compositeUnitsService.feetValue}, inchValue=${_compositeUnitsService.inchValue})');
            
            // Создаем и логируем DisplayState для feetInch результата
            final displayState = DisplayState.feetInch(
              feetValue: _compositeUnitsService.feetValue,
              inchValue: _compositeUnitsService.inchValue,
            );
            _logDisplayState(displayState);
            return;
          } else {
            setDisplay(result);
            if (_compositeUnitsService.waitingForSecondUnit && 
                _compositeUnitsService.feetValue > 0) {
              setLeftUnitDisplay('Feet');
              setRightUnitDisplay('');
            } else if (_compositeUnitsService.inchValue > 0) {
              setLeftUnitDisplay('');
              setRightUnitDisplay('Inch');
            } else {
              setLeftUnitDisplay('');
              setRightUnitDisplay('');
            }
            print('_updateDisplay: показываем результат: $result');
            
            // Создаем и логируем DisplayState для результата
            final displayState = DisplayState.result(result);
            _logDisplayState(displayState);
            return;
          }
        }
      }
    } else {
      // Обычная логика отображения
      if (expression.isNotEmpty) {
        // Проверяем, содержит ли выражение составные единицы (формат "2' 6" или "+2' 6" или "+2' 63")
        // Используем более гибкое регулярное выражение, которое находит составные единицы даже если после них есть дополнительные символы
        // Паттерн ищет: число + апостроф + пробел + число (опционально дробь) + любые дополнительные символы
        final compositeUnitsRegex = RegExp(r"(\d+)'\s+(\d+(?:\.\d+)?)(?:\s+(\d+)/(\d+))?");
        final hasCompositeUnitsInExpression = compositeUnitsRegex.hasMatch(expression);
        
        // Также проверяем, есть ли в выражении символ ' (апостроф), что указывает на составные единицы
        final hasApostrophe = expression.contains("'");
        
        // Извлекаем оператор перед составными единицами (если есть)
        String operatorBefore = '';
        String expressionWithoutOperator = expression;
        
        if (hasCompositeUnitsInExpression || hasApostrophe) {
          // Проверяем, есть ли оператор перед составными единицами
          // Ищем паттерн: оператор + пробелы + составные единицы (например, "+2' 6" или "+2' 63")
          final operatorBeforeCompositeMatch = RegExp(r"^([+\-*/×÷])\s*(\d+)'").firstMatch(expression);
          if (operatorBeforeCompositeMatch != null) {
            operatorBefore = operatorBeforeCompositeMatch.group(1)!;
            // Берем часть выражения начиная с составных единиц (без оператора)
            expressionWithoutOperator = expression.substring(operatorBeforeCompositeMatch.group(1)!.length).trim();
          }
        }
        
        // Парсим выражение для отображения
        // Если выражение содержит составные единицы, нужно правильно извлечь их для отображения
        String cleanExpression = expressionWithoutOperator.replaceAll("'", '').replaceAll('"', '');
        
        // Проверяем, есть ли новое значение после составных единиц (пользователь начал вводить новое значение после оператора)
        String newValueAfterComposite = '';
        bool hasNewValueAfterComposite = false;
        
        if (hasCompositeUnitsInExpression || hasApostrophe) {
          final match = compositeUnitsRegex.firstMatch(expression);
          if (match != null) {
            // Извлекаем часть после составных единиц
            final afterComposite = expression.substring(match.end).trim();
            if (afterComposite.isNotEmpty && !afterComposite.startsWith(RegExp(r'[+\-*/×÷]'))) {
              // Это новое значение, которое пользователь вводит после оператора
              hasNewValueAfterComposite = true;
              newValueAfterComposite = afterComposite.replaceAll("'", '').replaceAll('"', '');
              // Показываем только новое значение на дисплее
              cleanExpression = newValueAfterComposite;
            } else {
              // Нет нового значения - показываем составные единицы
              final feet = match.group(1)!;
              final inches = match.group(2) ?? '';
              // Форматируем для отображения в формате "2 - 6"
              if (inches.isNotEmpty) {
                cleanExpression = '$feet - $inches';
              } else {
                cleanExpression = feet;
              }
            }
          } else if (hasApostrophe) {
            // Если есть апостроф, но регулярное выражение не нашло совпадение,
            // значит выражение может быть в формате "+2' 63" (где 63 - это новое значение)
            final apostropheIndex = expression.indexOf("'");
            if (apostropheIndex > 0) {
              final afterApostrophe = expression.substring(apostropheIndex + 1).trim();
              // Проверяем, есть ли пробел после апострофа (это означает, что есть составные единицы)
              // Если пробела нет или после пробела идет число без пробела, это может быть новое значение
              final secondValueParts = afterApostrophe.split(RegExp(r'\s+'));
              if (secondValueParts.length > 1) {
                // Есть пробел - это составные единицы "6 3" или "6"
                final firstValue = expression.substring(0, apostropheIndex).replaceAll(RegExp(r'^[+\-*/×÷]\s*'), '');
                final secondValue = secondValueParts[0];
                cleanExpression = '$firstValue - $secondValue';
                // Если есть дополнительные части после пробела, это может быть новое значение
                if (secondValueParts.length > 1) {
                  final possibleNewValue = secondValueParts.sublist(1).join(' ');
                  if (RegExp(r'^\d+').hasMatch(possibleNewValue)) {
                    hasNewValueAfterComposite = true;
                    newValueAfterComposite = possibleNewValue;
                    cleanExpression = newValueAfterComposite;
                  }
                }
              } else {
                // Нет пробела или один элемент - проверяем, это новое значение или часть составных единиц
                // Если выражение начинается с оператора и содержит только одну часть после апострофа,
                // это может быть новое значение, которое пользователь вводит
                if (operatorBefore.isNotEmpty && RegExp(r'^\d+').hasMatch(afterApostrophe)) {
                  hasNewValueAfterComposite = true;
                  newValueAfterComposite = afterApostrophe;
                  cleanExpression = newValueAfterComposite;
                } else {
                  final beforeApostrophe = expression.substring(0, apostropheIndex);
                  final firstValue = beforeApostrophe.replaceAll(RegExp(r'^[+\-*/×÷]\s*'), '');
                  cleanExpression = firstValue;
                }
              }
            }
          }
        }
        
        setDisplay(cleanExpression);
        
        // Устанавливаем оператор отдельно
        setOperatorBeforeComposite(operatorBefore);
        
        // Если пользователь вводит новое значение после оператора, скрываем единицы измерения
        if (hasNewValueAfterComposite) {
          // Пользователь вводит новое значение - скрываем единицы измерения и первое значение
          setLeftUnitDisplay('');
          setRightUnitDisplay('');
          setOperatorBeforeComposite('');
          print('_updateDisplay: показываем только новое значение "$newValueAfterComposite", скрываем первое значение и единицы');
        } else if (hasCompositeUnitsInExpression || hasApostrophe) {
          // Если выражение содержит составные единицы, показываем единицы измерения
          setLeftUnitDisplay('Feet');
          setRightUnitDisplay('Inch');
          print('_updateDisplay: выражение содержит составные единицы, показываем единицы измерения, оператор: "$operatorBefore"');
        } else if (_compositeUnitsService.waitingForSecondUnit && 
                   _compositeUnitsService.feetValue > 0) {
          // Пользователь вводит новое значение - показываем его в основной области, а предыдущее значение сдвигаем на второе место
          setLeftUnitDisplay('${_compositeUnitsService.feetValue.toInt()} Feet');
          setRightUnitDisplay('');
          setOperatorBeforeComposite('');
          print('_updateDisplay: показываем новое значение "$expression" в основной области, "${_compositeUnitsService.feetValue.toInt()} Feet" сдвинуто на второе место');
        } else {
          setLeftUnitDisplay('');
          setRightUnitDisplay('');
          setOperatorBeforeComposite('');
        }
        print('_updateDisplay: показываем выражение: $expression');
        
        // ❗ КРИТИЧЕСКИ ВАЖНО: создаем DisplayState для обычного выражения
        // Это ключевое место, где может быть путаница между бинарным делением и дробью
        // Если expression содержит "/", это ВСЕГДА бинарное деление в режиме expression
        final displayState = DisplayState.expression(cleanExpression);
        _logDisplayState(displayState);
        return;
      } else {
        // Проверяем, есть ли у нас составные единицы для отображения
        if (_compositeUnitsService.feetValue > 0 || 
            _compositeUnitsService.inchValue > 0) {
          // Отображаем в формате составных единиц
          if (_compositeUnitsService.feetValue > 0 && 
              _compositeUnitsService.inchValue > 0) {
            setDisplay('${_compositeUnitsService.feetValue.toInt()} - ${formatResult(_compositeUnitsService.inchValue)}');
            // Устанавливаем единицы измерения
            setLeftUnitDisplay('Feet');
            setRightUnitDisplay('Inch');
            print('_updateDisplay: показываем составные единицы: ${_compositeUnitsService.feetValue.toInt()} Feet - ${formatResult(_compositeUnitsService.inchValue)} Inch');
            print('_updateDisplay: установлены единицы в блоке else - leftUnitDisplay="Feet", rightUnitDisplay="Inch"');
            print('_updateDisplay завершен: feetValue=${_compositeUnitsService.feetValue}, inchValue=${_compositeUnitsService.inchValue}');
            
            final displayState = DisplayState.feetInch(
              feetValue: _compositeUnitsService.feetValue,
              inchValue: _compositeUnitsService.inchValue,
            );
            _logDisplayState(displayState);
            return;
          } else if (_compositeUnitsService.feetValue > 0) {
            setDisplay('${_compositeUnitsService.feetValue.toInt()}');
            setLeftUnitDisplay('Feet');
            setRightUnitDisplay('');
            
            final displayState = DisplayState.feetInch(
              feetValue: _compositeUnitsService.feetValue,
              inchValue: 0.0,
            );
            _logDisplayState(displayState);
            return;
          } else if (_compositeUnitsService.inchValue > 0) {
            setDisplay(formatResult(_compositeUnitsService.inchValue));
            setLeftUnitDisplay('');
            setRightUnitDisplay('Inch');
            
            final displayState = DisplayState.feetInch(
              feetValue: 0.0,
              inchValue: _compositeUnitsService.inchValue,
            );
            _logDisplayState(displayState);
            return;
          }
        } else {
          // Показываем только результат
          setDisplay(result);
          if (_compositeUnitsService.waitingForSecondUnit && 
              _compositeUnitsService.feetValue > 0) {
            setLeftUnitDisplay('Feet');
            setRightUnitDisplay('');
          } else {
            setLeftUnitDisplay('');
            setRightUnitDisplay('');
          }
        }
        print('_updateDisplay: показываем результат: $result');
        
        // Создаем и логируем DisplayState для результата
        final displayState = DisplayState.result(result);
        _logDisplayState(displayState);
        return;
      }
    }
    print('_updateDisplay завершен: feetValue=${_compositeUnitsService.feetValue}, inchValue=${_compositeUnitsService.inchValue}');
  }

  /// Логирование состояния дисплея
  /// 
  /// ❗ КРИТИЧЕСКИ ВАЖНО: логируем РЕАЛЬНОЕ состояние дисплея,
  /// а не флаги hasFractionInput и т.д.
  void _logDisplayState(DisplayState state) {
    switch (state.kind) {
      case DisplayKind.fraction:
        debugPrint(
          '[DISPLAY] FRACTION ${state.numerator} / ${state.denominator}',
        );
        break;

      case DisplayKind.expression:
        debugPrint(
          '[DISPLAY] EXPRESSION "${state.text}"',
        );
        break;

      case DisplayKind.result:
        debugPrint(
          '[DISPLAY] RESULT "${state.text}"',
        );
        break;

      case DisplayKind.feetInch:
        if (state.numerator != null && state.denominator != null) {
          debugPrint(
            '[DISPLAY] FEET-INCH ${state.feetValue}\' ${state.inchValue}" ${state.numerator}/${state.denominator}',
          );
        } else {
          debugPrint(
            '[DISPLAY] FEET-INCH ${state.feetValue}\' ${state.inchValue}"',
          );
        }
        break;
    }
  }
}

