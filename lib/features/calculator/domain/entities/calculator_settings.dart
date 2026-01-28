/// Calculator settings.
class CalculatorSettings {
  /// Angle mode (degrees or radians).
  final AngleMode angleMode;

  /// Number of decimal places to display.
  final int decimalPlaces;

  /// Theme mode (light or dark).
  final ThemeMode themeMode;

  /// Constructor.
  const CalculatorSettings({
    this.angleMode = AngleMode.degrees,
    this.decimalPlaces = 10,
    this.themeMode = ThemeMode.system,
  });

  /// Copy with new values.
  CalculatorSettings copyWith({
    AngleMode? angleMode,
    int? decimalPlaces,
    ThemeMode? themeMode,
  }) {
    return CalculatorSettings(
      angleMode: angleMode ?? this.angleMode,
      decimalPlaces: decimalPlaces ?? this.decimalPlaces,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// Angle mode enumeration.
enum AngleMode {
  /// Degrees.
  degrees,

  /// Radians.
  radians,
}

/// Theme mode enumeration.
enum ThemeMode {
  /// System theme.
  system,

  /// Light theme.
  light,

  /// Dark theme.
  dark,
}
