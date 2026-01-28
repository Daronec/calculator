import 'calculator.dart';
import 'calculator_category.dart';

/// {@template calculator_descriptor.class}
/// Дескриптор калькулятора.
/// 
/// Содержит метаданные калькулятора для UI:
/// - уникальный идентификатор
/// - название
/// - категория
/// - сам калькулятор
/// 
/// UI работает только с дескрипторами, не с Calculator напрямую.
/// {@endtemplate}
class CalculatorDescriptor {
  /// Уникальный идентификатор калькулятора
  final String id;

  /// Название калькулятора
  final String title;

  /// Категория калькулятора
  final CalculatorCategory category;

  /// Калькулятор
  final Calculator calculator;

  /// {@macro calculator_descriptor.class}
  const CalculatorDescriptor({
    required this.id,
    required this.title,
    required this.category,
    required this.calculator,
  });
}

