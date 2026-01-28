/// {@template unit_category.class}
/// Категория единиц измерения.
/// {@endtemplate}
enum UnitCategory {
  /// Длина
  length('Длина', '📏'),
  
  /// Масса
  mass('Масса', '⚖️'),
  
  /// Время
  time('Время', '⏰'),
  
  /// Температура
  temperature('Температура', '🌡️');

  /// Название категории
  final String name;
  
  /// Эмодзи для категории
  final String emoji;

  /// {@macro unit_category.class}
  const UnitCategory(this.name, this.emoji);
}
