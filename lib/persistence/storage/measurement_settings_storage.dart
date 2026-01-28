import 'package:shared_preferences/shared_preferences.dart';

/// {@template measurement_settings_storage.class}
/// Хранилище для настроек единиц измерения.
/// {@endtemplate}
class MeasurementSettingsStorage {
  static const String _measurementSystemKey = 'measurement_system';

  /// Получить систему единиц измерения
  Future<String?> getMeasurementSystem() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_measurementSystemKey);
  }

  /// Установить систему единиц измерения
  Future<void> setMeasurementSystem(String system) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_measurementSystemKey, system);
  }
}
