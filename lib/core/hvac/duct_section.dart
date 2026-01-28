import 'local_resistance.dart';

/// {@template duct_section.class}
/// Участок воздуховода.
/// 
/// Модель данных для одного участка сети воздуховодов.
/// {@endtemplate}
class DuctSection {
  /// Длина участка (м)
  final double length;

  /// Гидравлическое сопротивление на единицу длины (Па/м)
  final double hydraulicResistance;

  /// Местные сопротивления на участке
  final List<LocalResistance> locals;

  /// {@macro duct_section.class}
  const DuctSection({
    required this.length,
    required this.hydraulicResistance,
    this.locals = const [],
  });
}

