import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';
import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:flutter/foundation.dart';

/// Состояние отображения для UI
/// 
/// Используется для передачи данных от DisplayService к UI виджетам.
class CalculatorDisplayViewState {
  /// Главный текст результата
  final String mainText;

  /// Сообщение об ошибке (если есть)
  final String? errorText;

  /// Секции производных значений
  final List<DerivedSection> derivedSections;

  const CalculatorDisplayViewState({
    required this.mainText,
    this.errorText,
    this.derivedSections = const [],
  });

  CalculatorDisplayViewState copyWith({
    String? mainText,
    String? errorText,
    List<DerivedSection>? derivedSections,
  }) {
    return CalculatorDisplayViewState(
      mainText: mainText ?? this.mainText,
      errorText: errorText ?? this.errorText,
      derivedSections: derivedSections ?? this.derivedSections,
    );
  }
}

/// UI-реализация CalculatorDisplayService
/// 
/// Использует ValueNotifier для уведомления UI об изменениях.
/// Создаётся в UI-слое и передаётся в WM.
class CalculatorDisplayController implements ICalculatorDisplayService {
  /// Notifier для уведомления UI об изменениях
  final ValueNotifier<CalculatorDisplayViewState> notifier;

  /// Текущее состояние
  CalculatorDisplayViewState get state => notifier.value;

  CalculatorDisplayController()
      : notifier = ValueNotifier(
          const CalculatorDisplayViewState(
            mainText: '0',
          ),
        );

  DisplayResultKind _resultKind = DisplayResultKind.arithmetic;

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
    
    final formatted = _formatByKind(value);
    final displayText = unit.isNotEmpty ? '$formatted $unit' : formatted;
    
    notifier.value = CalculatorDisplayViewState(
      mainText: displayText,
      errorText: null, // ошибка очищается при успешном результате
      derivedSections: notifier.value.derivedSections, // сохраняем derived
    );
  }
  
  String _formatByKind(double value) {
    switch (_resultKind) {
      case DisplayResultKind.arithmetic:
        return _format(value);
      case DisplayResultKind.fraction:
        return _formatFraction(value);
      case DisplayResultKind.composite:
        return _format(value); // Упрощённо, в реальности нужна полная логика
      case DisplayResultKind.pipe:
        return _format(value);
      case DisplayResultKind.error:
        return 'ERROR';
    }
  }
  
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
    return _format(value);
  }

  @override
  void showError(String message) {
    notifier.value = CalculatorDisplayViewState(
      mainText: message,
      errorText: message,
      derivedSections: const [], // ошибка очищает derived
    );
  }

  @override
  void updateSecondaryValues(List<DerivedSection> sections) {
    notifier.value = CalculatorDisplayViewState(
      mainText: notifier.value.mainText, // сохраняем main result
      errorText: null,
      derivedSections: sections,
    );
  }

  @override
  void clearSecondaryValues() {
    notifier.value = CalculatorDisplayViewState(
      mainText: notifier.value.mainText, // сохраняем main result
      errorText: null,
      derivedSections: const [],
    );
  }

  // Остальные методы интерфейса (для совместимости)
  @override
  String formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    final formatted = value.toStringAsFixed(6);
    return formatted
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  @override
  String formatCompositeUnits(
    double feet,
    double inches,
    double numerator,
    double denominator,
  ) {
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

    final gcd = _gcd(numerator.toInt(), denominator.toInt());
    final simplifiedNum = (numerator / gcd).toInt();
    final simplifiedDen = (denominator / gcd).toInt();

    if (simplifiedDen == 1) {
      return simplifiedNum.toString();
    }

    return '$simplifiedNum/$simplifiedDen';
  }

  @override
  void updateDisplay() {
    // UI обновляется автоматически через notifier
  }

  @override
  String getDisplayString() {
    return notifier.value.mainText;
  }

  @override
  void setDisplayString(String value) {
    notifier.value = CalculatorDisplayViewState(
      mainText: value,
      errorText: null,
      derivedSections: notifier.value.derivedSections,
    );
  }

  @override
  void clearDisplay() {
    _resultKind = DisplayResultKind.arithmetic;
    notifier.value = const CalculatorDisplayViewState(
      mainText: '0',
    );
  }

  /// Форматирование числа для отображения
  String _format(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    final formatted = value.toStringAsFixed(6);
    return formatted
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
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

  /// Освобождение ресурсов
  void dispose() {
    notifier.dispose();
  }
}
