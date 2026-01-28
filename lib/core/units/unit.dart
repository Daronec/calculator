import 'quantity.dart';

/// {@template unit.class}
/// Единица измерения.
/// 
/// Описывает единицу измерения с коэффициентом перевода в базовую единицу.
/// {@endtemplate}
class Unit {
  /// Уникальный идентификатор единицы (например, "m", "mm", "bar")
  final String id;

  /// Символ единицы для отображения (например, "м", "мм", "бар")
  final String symbol;

  /// Физическая величина, к которой относится единица
  final Quantity quantity;

  /// Коэффициент перевода в базовую единицу
  /// 
  /// Например, для длины в метрах: 1.0
  /// Для миллиметров: 0.001
  final double toBase;

  /// {@macro unit.class}
  const Unit({
    required this.id,
    required this.symbol,
    required this.quantity,
    required this.toBase,
  });

  /// Конвертирует значение в базовую единицу
  double convertToBase(double value) {
    return value * toBase;
  }

  /// Конвертирует значение из базовой единицы
  double convertFromBase(double baseValue) {
    return baseValue / toBase;
  }
}

