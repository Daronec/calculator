import 'package:calc/features/calculator/domain/hydraulics/roughness.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_catalog_legacy.dart';

/// Спецификация трубы для v1.3 (Pipe & Fittings Catalog)
/// 
/// Объединяет геометрические данные из PipeCatalog
/// с шероховатостью материала для гидравлических расчётов.
class PipeSpec {
  /// Материал трубы
  final PipeMaterial material;
  
  /// Номинальный размер в дюймах
  final double nominalInch;
  
  /// Внутренний диаметр в метрах (SI)
  final double innerDiameter_m;
  
  /// Внешний диаметр в метрах (SI)
  final double outerDiameter_m;
  
  /// Абсолютная шероховатость в метрах (SI)
  final double roughness_m;

  const PipeSpec({
    required this.material,
    required this.nominalInch,
    required this.innerDiameter_m,
    required this.outerDiameter_m,
    required this.roughness_m,
  });

  /// Создать из PipeStandardEntry и материала
  /// 
  /// Автоматически определяет roughness по материалу.
  factory PipeSpec.fromCatalogEntry({
    required PipeMaterial material,
    required PipeStandardEntry entry,
  }) {
    return PipeSpec(
      material: material,
      nominalInch: entry.nominalInch,
      innerDiameter_m: entry.innerDiameter_m,
      outerDiameter_m: entry.outerDiameter_m,
      roughness_m: _getRoughnessForMaterial(material),
    );
  }

  /// Получить шероховатость по материалу
  static double _getRoughnessForMaterial(PipeMaterial material) {
    switch (material) {
      case PipeMaterial.steel:
        return Roughness.steel;
      case PipeMaterial.pvc:
        return Roughness.pvc;
      case PipeMaterial.copper:
        return Roughness.copper;
    }
  }
}
