import 'package:calc/features/calculator/domain/errors/calculation_error.dart';
import 'package:calc/features/calculator/domain/fittings/fitting_spec.dart';

/// Каталог фитингов для v1.3
/// 
/// Простой lookup-слой без бизнес-логики.
class FittingsCatalog {
  final List<FittingSpec> fittings;

  const FittingsCatalog(this.fittings);

  /// Найти фитинг по типу, варианту и углу
  /// 
  /// Выбрасывает CalculationError.notSupported, если фитинг не найден.
  FittingSpec find({
    required String type,
    required String variant,
    int? angleDeg,
  }) {
    try {
      return fittings.firstWhere(
        (f) =>
            f.type == type &&
            f.variant == variant &&
            f.angleDeg == angleDeg,
      );
    } catch (_) {
      throw CalculationError.notSupported(
        'Fitting not found: $type ($variant${angleDeg != null ? ', $angleDeg°' : ''})',
      );
    }
  }

  /// Для UI: варианты по типу
  List<FittingSpec> listByType(String type) {
    return fittings.where((f) => f.type == type).toList();
  }

  /// Получить список доступных типов фитингов
  List<String> getAvailableTypes() {
    return fittings.map((f) => f.type).toSet().toList();
  }
}
