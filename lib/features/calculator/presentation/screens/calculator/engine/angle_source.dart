/// {@template angle_source.class}
/// Источник угла.
///
/// Определяет, откуда получен угол:
/// - manual: введён пользователем
/// - calculated: получен из расчёта (Offset / Run / Travel)
/// {@endtemplate}
enum AngleSource {
  /// Угол введён пользователем
  manual,

  /// Угол получен из расчёта (Offset / Run / Travel)
  calculated,
}
