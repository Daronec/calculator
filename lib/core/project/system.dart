import 'calculation_entry.dart';
import 'system_type.dart';

/// {@template system.class}
/// Инженерная система в проекте.
/// 
/// Представляет логическую группу расчётов для одной инженерной системы
/// (например, вентиляция первого этажа).
/// {@endtemplate}
class System {
  /// Уникальный идентификатор системы
  final String id;

  /// Тип системы
  final SystemType type;

  /// Название системы
  final String name;

  /// Список расчётов в системе
  final List<CalculationEntry> calculations;

  /// {@macro system.class}
  const System({
    required this.id,
    required this.type,
    required this.name,
    this.calculations = const [],
  });
}

