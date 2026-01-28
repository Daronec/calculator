/// {@template fitting_radius.class}
/// 
/// @deprecated Используйте [Elbow] из `domain/geometry/elbow.dart` вместо этого.
/// Этот класс будет удален после завершения рефакторинга (ШАГ 5).
/// 
/// Радиусы фитинга для вычисления дуг (IARC, CARC, OARC).
/// Содержит центральный радиус (CLR - Center Line Radius) по стандарту ASME B16.9.
/// Внутренний и внешний радиусы вычисляются динамически на основе CLR и OD трубы.
/// {@endtemplate}
/// 
/// @deprecated Используйте Elbow из domain/geometry/elbow.dart
@Deprecated('Используйте Elbow из domain/geometry/elbow.dart')
class FittingRadius {
  /// Центральный радиус (CLR - Center Line Radius, CARC - Center Arc Radius) в дюймах
  /// По стандарту ASME B16.9:
  /// - Long Radius: CLR = 1.5 × NPS
  /// - Short Radius: CLR = 1.0 × NPS
  final double centerRadius;

  /// {@macro fitting_radius.class}
  const FittingRadius({
    required this.centerRadius,
  });

  /// Создать FittingRadius из JSON
  /// JSON содержит только centerRadius (CLR)
  factory FittingRadius.fromJson(Map<String, dynamic> json) {
    return FittingRadius(
      centerRadius: (json['centerRadius'] as num).toDouble(),
    );
  }

  /// Преобразовать FittingRadius в JSON
  Map<String, dynamic> toJson() {
    return {
      'centerRadius': centerRadius,
    };
  }

  /// Вычислить внутренний радиус (IARC) на основе OD трубы
  /// Формула: innerRadius = centerRadius - (OD / 2)
  double calculateInnerRadius(double odInch) {
    return centerRadius - (odInch / 2);
  }

  /// Вычислить внешний радиус (OARC) на основе OD трубы
  /// Формула: outerRadius = centerRadius + (OD / 2)
  double calculateOuterRadius(double odInch) {
    return centerRadius + (odInch / 2);
  }

  /// Получить внутренний радиус (IARC) - для обратной совместимости
  /// Требует OD для вычисления
  @Deprecated('Используйте calculateInnerRadius(odInch) вместо этого')
  double get innerRadius => throw UnsupportedError(
        'innerRadius вычисляется динамически. Используйте calculateInnerRadius(odInch)',
      );

  /// Получить внешний радиус (OARC) - для обратной совместимости
  /// Требует OD для вычисления
  @Deprecated('Используйте calculateOuterRadius(odInch) вместо этого')
  double get outerRadius => throw UnsupportedError(
        'outerRadius вычисляется динамически. Используйте calculateOuterRadius(odInch)',
      );

  @override
  String toString() {
    return 'FittingRadius(CLR: ${centerRadius}")';
  }
}
