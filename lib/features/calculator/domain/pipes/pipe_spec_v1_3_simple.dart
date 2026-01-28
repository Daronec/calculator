/// Спецификация трубы для v1.3 (Pipe & Fittings Catalog)
/// 
/// Простая модель с данными в SI единицах.
/// Никаких вычислений — только паспорт трубы.
class PipeSpec {
  /// Материал трубы (steel, pvc, copper)
  final String material;

  /// Nominal Pipe Size (inch)
  final double nominalInch;

  /// Inner diameter (meters, SI)
  final double innerDiameter_m;

  /// Outer diameter (meters, SI)
  final double outerDiameter_m;

  /// Absolute roughness (meters)
  final double roughness_m;

  const PipeSpec({
    required this.material,
    required this.nominalInch,
    required this.innerDiameter_m,
    required this.outerDiameter_m,
    required this.roughness_m,
  });
}
