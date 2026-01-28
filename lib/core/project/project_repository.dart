import 'project.dart';

/// {@template project_repository.class}
/// Репозиторий для работы с проектами.
/// 
/// Абстракция для хранения и загрузки проектов.
/// Реализации могут использовать локальное хранилище (Hive, Isar, SQLite)
/// или облачное хранилище.
/// {@endtemplate}
abstract class ProjectRepository {
  /// Загрузить все проекты
  Future<List<Project>> loadProjects();

  /// Сохранить проект
  Future<void> saveProject(Project project);

  /// Удалить проект
  Future<void> deleteProject(String projectId);

  /// Загрузить проект по ID
  Future<Project?> loadProject(String projectId);
}

