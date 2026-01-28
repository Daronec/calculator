import '../../../display/derived_models.dart';
import 'display_result_kind.dart';

/// {@template calculator_display_service.class}
/// Сервис для управления отображением калькулятора.
/// Отвечает за форматирование и обновление отображения результатов.
/// 
/// ❗ ПРАВИЛО: Main Result ≠ Secondary Values
/// Они никогда не смешиваются.
/// 
/// v1.2: Использует структурированные модели DerivedSection для derived значений.
/// 
/// ❗ АРХИТЕКТУРНОЕ ПРАВИЛО:
/// Этот сервис находится в presentation, потому что зависит от UI-моделей (DerivedSection).
/// Domain-сервисы не должны знать о presentation-моделях.
/// {@endtemplate}
abstract interface class ICalculatorDisplayService {
  /// Форматировать результат для отображения
  String formatResult(double value);
  
  /// Форматировать составные единицы для отображения
  String formatCompositeUnits(double feet, double inches, double numerator, double denominator);
  
  /// Форматировать дробь для отображения
  String formatFraction(double numerator, double denominator);
  
  /// Обновить главный результат
  /// 
  /// Используется ТОЛЬКО для основного результата расчета (valueSI).
  /// Никогда не используется для derived значений.
  /// 
  /// ❗ ГАРАНТИЯ: Main Result всегда попадает в главное поле отображения.
  /// Никогда не попадает в currentUnit, leftUnitDisplay, rightUnitDisplay.
  /// 
  /// [kind] - тип результата для детерминированного форматирования.
  /// Если не указан, используется текущий контекст.
  void updateMainResult({
    required double value,
    required String unit,
    DisplayResultKind? kind,
  });
  
  /// Установить тип результата для отображения
  /// 
  /// Используется для явного указания контекста форматирования.
  void setDisplayResultKind(DisplayResultKind kind);
  
  /// Получить текущий тип результата для отображения
  /// 
  /// Используется для передачи контекста форматирования в UI компоненты.
  DisplayResultKind get displayResultKind;
  
  /// Показать ошибку в главном дисплее
  /// 
  /// Используется ТОЛЬКО для отображения ошибок расчета.
  /// Ошибка показывается в главном поле, без единиц и без secondary значений.
  /// 
  /// ❗ ГАРАНТИЯ: Ошибка никогда не попадает в secondary / currentUnit.
  void showError(String message);
  
  /// Обновить вторичные значения (derived)
  /// 
  /// Используется для отображения производных величин из CalculationResult.derived.
  /// Например: ID, L, Radius, velocity, Re, f, режим течения и т.д.
  /// 
  /// v1.2: Использует структурированные секции для группировки related значений.
  /// 
  /// ❗ ГАРАНТИЯ: Secondary values никогда не заменяют main result.
  /// Отображаются отдельно, в secondary display зоне.
  void updateSecondaryValues(List<DerivedSection> sections);
  
  /// Очистить вторичные значения
  /// 
  /// Вызывается когда нет derived значений или при ошибке.
  void clearSecondaryValues();
  
  /// Обновить отображение
  void updateDisplay();
  
  /// Получить строку отображения
  String getDisplayString();
  
  /// Установить строку отображения
  void setDisplayString(String value);
  
  /// Очистить отображение
  void clearDisplay();
}

/// {@macro calculator_display_service.class}
final class CalculatorDisplayService implements ICalculatorDisplayService {
  String _displayString = '0';
  DisplayResultKind _resultKind = DisplayResultKind.arithmetic;

  @override
  String formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    } else {
      // Убираем лишние нули в конце
      final formatted = value.toStringAsFixed(6);
      return formatted.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
  }

  @override
  String formatCompositeUnits(double feet, double inches, double numerator, double denominator) {
    final feetStr = feet > 0 ? feet.toInt().toString() : '';
    final inchesStr = inches > 0 ? formatResult(inches) : '';
    final fractionStr = formatFraction(numerator, denominator);
    
    if (feetStr.isNotEmpty && inchesStr.isNotEmpty) {
      if (fractionStr.isNotEmpty) {
        return '$feetStr - $inchesStr $fractionStr';
      } else {
        return '$feetStr - $inchesStr';
      }
    } else if (feetStr.isNotEmpty) {
      if (fractionStr.isNotEmpty) {
        return '$feetStr - 0 $fractionStr';
      } else {
        return feetStr;
      }
    } else if (inchesStr.isNotEmpty) {
      if (fractionStr.isNotEmpty) {
        return '$inchesStr $fractionStr';
      } else {
        return inchesStr;
      }
    } else {
      return '0';
    }
  }

  @override
  String formatFraction(double numerator, double denominator) {
    if (numerator == 0 || denominator == 0) {
      return '';
    }
    
    // Упрощаем дробь
    final gcd = _gcd(numerator.toInt(), denominator.toInt());
    final simplifiedNum = (numerator / gcd).toInt();
    final simplifiedDen = (denominator / gcd).toInt();
    
    if (simplifiedDen == 1) {
      return simplifiedNum.toString();
    }
    
    return '$simplifiedNum/$simplifiedDen';
  }

  @override
  void setDisplayResultKind(DisplayResultKind kind) {
    _resultKind = kind;
  }
  
  @override
  DisplayResultKind get displayResultKind => _resultKind;

  @override
  void updateMainResult({
    required double value,
    required String unit,
    DisplayResultKind? kind,
  }) {
    if (kind != null) {
      _resultKind = kind;
    }
    
    _displayString = _formatByKind(value, unit);
    print('Обновлен главный результат: $_displayString $unit (kind: $_resultKind)');
  }
  
  /// Форматирование результата по типу
  String _formatByKind(double value, String unit) {
    switch (_resultKind) {
      case DisplayResultKind.arithmetic:
        return _formatArithmetic(value);
        
      case DisplayResultKind.fraction:
        return _formatFraction(value);
        
      case DisplayResultKind.composite:
        return _formatComposite(value, unit);
        
      case DisplayResultKind.pipe:
        return _formatPipe(value, unit);
        
      case DisplayResultKind.error:
        return 'ERROR';
    }
  }
  
  /// Форматирование арифметического результата
  String _formatArithmetic(double value) {
    return formatResult(value);
  }
  
  /// Форматирование дроби
  /// 
  /// Конвертирует десятичное значение в дробь (например, 0.125 → 1/8).
  String _formatFraction(double value) {
    // Если значение целое, возвращаем как есть
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    
    // Пытаемся найти подходящую дробь с знаменателем до 64
    for (int den = 2; den <= 64; den *= 2) {
      final num = (value * den).round();
      final approx = num / den;
      
      // Если приближение достаточно точное (в пределах 0.001)
      if ((value - approx).abs() < 0.001) {
        final gcd = _gcd(num.abs(), den);
        final simplifiedNum = (num / gcd).toInt();
        final simplifiedDen = (den / gcd).toInt();
        
        if (simplifiedDen == 1) {
          return simplifiedNum.toString();
        }
        
        return '$simplifiedNum/$simplifiedDen';
      }
    }
    
    // Если не нашли подходящую дробь, возвращаем обычное форматирование
    return formatResult(value);
  }
  
  /// Форматирование составных единиц
  String _formatComposite(double value, String unit) {
    // Для composite нужны отдельные значения feet, inches, numerator, denominator
    // Здесь упрощённая версия - в реальности нужно парсить из value
    return formatResult(value);
  }
  
  /// Форматирование Pipe функций
  String _formatPipe(double value, String unit) {
    final formatted = formatResult(value);
    return unit.isNotEmpty ? '$formatted $unit' : formatted;
  }

  @override
  void showError(String message) {
    _displayString = message;
    print('Показана ошибка: $message');
  }

  @override
  void updateSecondaryValues(List<DerivedSection> sections) {
    print('Обновлены вторичные значения: ${sections.length} секций');
  }

  @override
  void clearSecondaryValues() {
    print('Вторичные значения очищены');
  }

  @override
  void updateDisplay() {
    // Логика обновления отображения
    print('Обновление отображения: $_displayString');
  }

  @override
  String getDisplayString() {
    return _displayString;
  }

  @override
  void setDisplayString(String value) {
    _displayString = value;
    print('Установлена строка отображения: $value');
  }

  @override
  void clearDisplay() {
    _displayString = '0';
    _resultKind = DisplayResultKind.arithmetic;
    print('Отображение очищено');
  }

  /// Вычисляет наибольший общий делитель
  int _gcd(int a, int b) {
    while (b != 0) {
      final temp = b;
      b = a % b;
      a = temp;
    }
    return a;
  }
}
