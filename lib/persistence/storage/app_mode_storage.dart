import 'package:calc/features/notebook/domain/app_mode.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template app_mode_storage.class}
/// Хранилище для режима работы приложения (normal / field).
/// {@endtemplate}
class AppModeStorage {
  static const String _appModeKey = 'app_mode';

  /// Получить режим работы приложения
  Future<AppMode> getAppMode() async {
    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_appModeKey);
    if (modeName == null) {
      return AppMode.normal; // По умолчанию normal
    }
    return AppMode.values.firstWhere(
      (mode) => mode.name == modeName,
      orElse: () => AppMode.normal,
    );
  }

  /// Установить режим работы приложения
  Future<void> setAppMode(AppMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appModeKey, mode.name);
  }
}

