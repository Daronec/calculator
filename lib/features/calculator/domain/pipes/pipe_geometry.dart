import 'package:calc/features/calculator/domain/pipes/pipe_catalog_legacy.dart';

/// Геометрия трубы
/// 
/// Чистые данные о геометрии трубы в SI единицах.
/// Все размеры в метрах (м).
class PipeGeometry {
  /// Внутренний диаметр в метрах
  final double innerDiameter_m;

  /// Внешний диаметр в метрах
  final double outerDiameter_m;

  const PipeGeometry({
    required this.innerDiameter_m,
    required this.outerDiameter_m,
  });

  /// Создать из записи каталога
  factory PipeGeometry.fromCatalogEntry(
    PipeStandardEntry entry,
  ) {
    return PipeGeometry(
      innerDiameter_m: entry.innerDiameter_m,
      outerDiameter_m: entry.outerDiameter_m,
    );
  }

  /// Толщина стенки в метрах
  double get thickness_m => (outerDiameter_m - innerDiameter_m) / 2.0;
}

/// Выбор трубы пользователем (UI модель)
/// 
/// Используется для выбора трубы в UI.
/// Не содержит геометрических данных, только идентификаторы.
class PipeSelection {
  final PipeMaterial material;
  final double nominalInch;
  final PipeSchedule schedule;

  const PipeSelection({
    required this.material,
    required this.nominalInch,
    required this.schedule,
  });

  /// Создать ключ для поиска в каталоге
  PipeKey toKey() {
    return PipeKey(
      material: material,
      nominalInch: nominalInch,
      schedule: schedule,
    );
  }
}
