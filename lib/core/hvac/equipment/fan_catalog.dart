import 'fan.dart';

/// {@template fan_catalog.class}
/// Каталог вентиляторов.
/// 
/// Источник данных о вентиляторах.
/// Может быть загружен из JSON, локального файла, API и т.д.
/// Архитектуре всё равно откуда данные.
/// {@endtemplate}
class FanCatalog {
  /// Список вентиляторов
  final List<Fan> fans;

  /// {@macro fan_catalog.class}
  const FanCatalog(this.fans);
}

