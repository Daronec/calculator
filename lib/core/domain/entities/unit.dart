/// {@template unit.class}
/// Единица измерения.
/// {@endtemplate}
class Unit {
  /// Уникальный идентификатор единицы
  final String id;
  
  /// Название единицы
  final String name;
  
  /// Сокращение единицы
  final String symbol;
  
  /// Коэффициент для конвертации в базовую единицу
  final double factor;
  
  /// Смещение для температурных единиц (для °C, °F)
  final double offset;

  /// {@macro unit.class}
  const Unit({
    required this.id,
    required this.name,
    required this.symbol,
    required this.factor,
    this.offset = 0.0,
  });

  /// Конвертирует значение в базовую единицу
  double toBase(double value) {
    return value * factor + offset;
  }

  /// Конвертирует значение из базовой единицы
  double fromBase(double value) {
    return (value - offset) / factor;
  }
}
