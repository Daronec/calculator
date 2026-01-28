import 'system.dart';

/// {@template project.class}
/// Проект (объект / заказ).
/// 
/// Контейнер для инженерных систем и расчётов.
/// Примеры: "Коттедж, Крылово", "Офис 3 этаж", "Производственный цех".
/// {@endtemplate}
class Project {
  /// Уникальный идентификатор проекта
  final String id;

  /// Название проекта
  final String name;

  /// Дата создания
  final DateTime createdAt;

  /// Список инженерных систем
  final List<System> systems;

  /// {@macro project.class}
  const Project({
    required this.id,
    required this.name,
    required this.createdAt,
    this.systems = const [],
  });
}

