/// {@template air_properties.class}
/// Свойства воздуха.
/// 
/// Физические параметры воздуха для расчётов.
/// {@endtemplate}
class AirProperties {
  /// Плотность воздуха (кг/м³)
  /// 
  /// Стандартное значение при 20°C и нормальном давлении.
  final double density;

  /// {@macro air_properties.class}
  const AirProperties({
    this.density = 1.2, // кг/м³ при 20°C
  });
}

