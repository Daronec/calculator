/// {@template angle_display_mode.class}
/// Режим отображения угла.
///
/// Циклическое переключение: DEG → % → IN/FT → DEG
/// {@endtemplate}
enum AngleDisplayMode {
  /// Угол в градусах (°)
  degree,

  /// Уклон в процентах (%)
  percent,

  /// Подъём в дюймах на фут (in/ft)
  inchPerFt,
}
