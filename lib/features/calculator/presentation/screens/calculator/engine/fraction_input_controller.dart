import 'package:calc/features/calculator/presentation/screens/calculator/engine/measurement_input_buffer.dart';
import 'package:flutter/foundation.dart';

/// {@template fraction_input_controller.class}
/// Контроллер ввода строительных дробей.
///
/// Ответственность:
/// - Обработка `/` как дробной черты
/// - Ввод числителя и знаменателя
/// - Финализация дроби в double
/// - Отображение дроби
///
/// ❌ НЕ знает:
/// - Expression
/// - Операторы
/// - ÷
/// - Conv
/// {@endtemplate}
class FractionInputController {
  final MeasurementInputBuffer buffer;
  final ValueNotifier<String> display;

  FractionInputController({
    required this.buffer,
    required this.display,
  });

  /// Обработка ввода цифры
  void onDigit(String d) {
    buffer.onDigit(d);
    display.value = buffer.display();
  }

  /// Обработка дробной черты `/`
  void onSlash() {
    buffer.onSlash();
    display.value = buffer.display();
  }

  /// Завершение ввода дроби и получение значения
  ///
  /// Возвращает значение дроби в double.
  /// Сбрасывает буфер после финализации.
  double finalize() {
    final value = buffer.finalize();
    buffer.reset();
    return value;
  }

  /// Сброс состояния
  void reset() {
    buffer.reset();
    display.value = '0';
  }

  /// Проверка, активен ли ввод дроби
  bool get isActive => buffer.isActive;
}
