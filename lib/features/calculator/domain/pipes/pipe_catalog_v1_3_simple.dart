import 'package:calc/features/calculator/domain/errors/calculation_error.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_spec_v1_3_simple.dart';

/// Каталог труб для v1.3
/// 
/// Простой lookup-слой без бизнес-логики.
class PipeCatalog {
  final List<PipeSpec> pipes;

  const PipeCatalog(this.pipes);

  /// Найти трубу по материалу и номинальному размеру
  /// 
  /// Выбрасывает CalculationError.notSupported, если труба не найдена.
  PipeSpec find({
    required String material,
    required double nominalInch,
  }) {
    try {
      return pipes.firstWhere(
        (p) =>
            p.material == material &&
            p.nominalInch == nominalInch,
      );
    } catch (_) {
      throw CalculationError.notSupported(
        'Pipe not found: $material $nominalInch"',
      );
    }
  }

  /// Для UI: список доступных размеров по материалу
  List<double> sizesForMaterial(String material) {
    return pipes
        .where((p) => p.material == material)
        .map((p) => p.nominalInch)
        .toSet()
        .toList()
      ..sort();
  }

  /// Получить список доступных материалов
  List<String> getAvailableMaterials() {
    return pipes.map((p) => p.material).toSet().toList();
  }
}
