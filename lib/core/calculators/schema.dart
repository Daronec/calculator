import 'field.dart';

/// {@template calculator_schema.class}
/// Схема калькулятора.
/// 
/// Описывает структуру калькулятора:
/// - название
/// - список полей ввода
/// {@endtemplate}
class CalculatorSchema {
  /// Название калькулятора
  final String title;

  /// Список полей ввода
  final List<Field> fields;

  /// {@macro calculator_schema.class}
  const CalculatorSchema({
    required this.title,
    required this.fields,
  });
}

