import 'package:shared_preferences/shared_preferences.dart';

/// Хранилище для режима Field Mode (полевой режим).
/// 
/// Field Mode - это режим для работы "в поле" с крупным шрифтом,
/// минимумом кнопок и приоритетом голосового ввода.
class FieldModeStorage {
  static const String _key = 'field_mode';

  /// Сохранить состояние Field Mode.
  Future<void> save(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, enabled);
  }

  /// Загрузить состояние Field Mode.
  /// 
  /// Возвращает `false` по умолчанию, если значение не установлено.
  Future<bool> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }
}
