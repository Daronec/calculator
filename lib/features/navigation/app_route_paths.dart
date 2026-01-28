/// List of all the paths that are used in navigation.
///
/// Have to been filled with the entries like this:
/// ```dart
/// /// Path description.
/// static const String flowPath = 'flowPath';
/// ```
abstract class AppRoutePaths {
  /// Path to calculator screen.
  static const home = '/';

  /// Path to calculator screen.
  static const calculatorFlow = 'calculator-flow';

  /// Path to calculator flow.
  static const calculatorScreen = 'calculator-screen';

  /// Path to history screen.
  static const historyScreen = 'history-screen';

  /// Path to history flow.
  static const historyFlow = '/history-flow';

  /// Path to paperless tape screen.
  static const paperlessTapeScreen = 'paperless-tape-screen';

  /// Path to paperless tape flow.
  static const paperlessTapeFlow = '/paperless-tape-flow';

  /// Path to calculations flow.
  static const calculationsFlow = 'calculations-flow';

  /// Path to notebook screen.
  static const notebookScreen = 'notebook-screen';

  /// Path to note editor screen.
  static const noteEditorScreen = 'note-editor-screen';

  /// Path to notebook flow.
  static const notebookFlow = 'notebook-flow';

  /// Path to measurement settings screen.
  static const measurementSettingsScreen = 'measurement-settings-screen';

  /// Path to settings screen.
  static const settingsScreen = 'settings-screen';
}
