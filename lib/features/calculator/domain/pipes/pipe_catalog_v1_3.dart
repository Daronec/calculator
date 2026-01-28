import 'package:calc/features/calculator/domain/errors/calculation_error.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_catalog_legacy.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_spec_v1_3.dart';

/// Расширенный каталог труб для v1.3
/// 
/// Объединяет существующий PipeCatalog с автоматическим определением
/// шероховатости по материалу.
class PipeCatalogV1_3 {
  final PipeCatalog _baseCatalog;

  const PipeCatalogV1_3(this._baseCatalog);

  /// Найти спецификацию трубы по материалу и номинальному размеру
  /// 
  /// Выбрасывает CalculationError.notSupported, если труба не найдена.
  PipeSpec find({
    required PipeMaterial material,
    required double nominalInch,
    PipeSchedule schedule = PipeSchedule.schedule40,
  }) {
    final entry = _baseCatalog.lookup(
      material: material,
      nominalInch: nominalInch,
      schedule: schedule,
    );

    if (entry == null) {
      throw CalculationError.notSupported(
        'Pipe not found: ${_materialToString(material)} $nominalInch"',
      );
    }

    return PipeSpec.fromCatalogEntry(
      material: material,
      entry: entry,
    );
  }

  /// Получить список доступных материалов
  List<PipeMaterial> getAvailableMaterials() {
    return _baseCatalog.getAvailableMaterials();
  }

  /// Получить список доступных размеров для материала
  List<double> getAvailableSizes(PipeMaterial material) {
    return _baseCatalog.getAvailableSizes(material);
  }

  String _materialToString(PipeMaterial material) {
    switch (material) {
      case PipeMaterial.steel:
        return 'steel';
      case PipeMaterial.copper:
        return 'copper';
      case PipeMaterial.pvc:
        return 'pvc';
    }
  }
}
