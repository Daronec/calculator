import 'package:calc/features/calculator/domain/hydraulics/local_loss.dart';

/// Спецификация фитинга для v1.3 (Pipe & Fittings Catalog)
/// 
/// Простая модель с данными K-factor.
/// Никаких вычислений — только паспорт фитинга.
class FittingSpec {
  /// Тип фитинга: elbow, tee, valve, reducer, entrance, exit
  final String type;

  /// Вариант: long_radius, short_radius, open, through, branch и т.п.
  final String variant;

  /// Угол (градусы), если применимо (например, 45, 90)
  final int? angleDeg;

  /// Коэффициент местного сопротивления K
  final double k;

  const FittingSpec({
    required this.type,
    required this.variant,
    this.angleDeg,
    required this.k,
  });

  /// Преобразовать в LocalLoss для использования в Engine
  LocalLoss toLocalLoss() {
    final name = angleDeg != null
        ? '$type ($variant, $angleDeg°)'
        : '$type ($variant)';
    return LocalLoss(name: name, k: k);
  }
}
