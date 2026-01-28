import 'package:calc/core/hvac/equipment/fan_selection_result.dart';
import 'package:flutter/foundation.dart';

/// {@template fan_catalog_wm.class}
/// WidgetModel для экрана каталога вентиляторов.
/// 
/// Только данные, без логики.
/// Всё уже сделал FanSelector.
/// {@endtemplate}
class FanCatalogWM extends ChangeNotifier {
  /// Результаты подбора вентиляторов
  final List<FanSelectionResult> results;

  /// {@macro fan_catalog_wm.class}
  FanCatalogWM(this.results);

  /// Подходящие вентиляторы
  List<FanSelectionResult> get suitable =>
      results.where((r) => r.fits).toList();

  /// Неподходящие вентиляторы
  List<FanSelectionResult> get unsuitable =>
      results.where((r) => !r.fits).toList();
}

