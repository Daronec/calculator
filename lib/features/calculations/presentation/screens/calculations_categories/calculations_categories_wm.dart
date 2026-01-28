import 'package:auto_route/auto_route.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/features/calculations/domain/entities/calculation_category.dart';
import 'package:calc/features/calculations/domain/entities/calculation_subcategory.dart';
import 'package:calc/features/calculations/presentation/screens/calculations_categories/calculations_categories_model.dart';
import 'package:calc/features/calculations/presentation/screens/calculations_categories/calculations_categories_screen.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

/// DI factory for [CalculationsCategoriesWM].
CalculationsCategoriesWM defaultCalculationsCategoriesWMFactory(BuildContext context) {
  final snackController = SnackQueueProvider.of(context);
  return CalculationsCategoriesWM(
    CalculationsCategoriesModel(),
    snackController: snackController,
  );
}

/// Interface for [CalculationsCategoriesWM].
abstract interface class ICalculationsCategoriesWM implements IBaseWidgetModel {
  /// Раскрытые категории
  ValueNotifier<Set<CalculationCategory>> get expandedCategories;

  /// Переключить раскрытие категории
  void toggleCategory(CalculationCategory category);

  /// Выбрать подкатегорию расчетов
  void selectSubcategory(CalculationSubcategory subcategory);

  /// Открыть настройки единиц измерения
  void openMeasurementSettings();
}

/// {@template calculations_categories_wm.class}
/// [WidgetModel] for [CalculationsCategoriesScreen].
/// {@endtemplate}
final class CalculationsCategoriesWM extends BaseWidgetModel<CalculationsCategoriesScreen, CalculationsCategoriesModel> implements ICalculationsCategoriesWM {

  @override
  late final ValueNotifier<Set<CalculationCategory>> expandedCategories = ValueNotifier<Set<CalculationCategory>>({});

  /// {@macro calculations_categories_wm.class}
  CalculationsCategoriesWM(
    super._model, {
    required super.snackController,
  });

  @override
  void toggleCategory(CalculationCategory category) {
    final currentExpanded = Set<CalculationCategory>.from(expandedCategories.value);
    if (currentExpanded.contains(category)) {
      currentExpanded.remove(category);
    } else {
      currentExpanded.add(category);
    }
    expandedCategories.value = currentExpanded;
    debugPrint('CalculationsCategoriesWM: переключена категория: ${category.name}, раскрыто: ${currentExpanded.contains(category)}');
  }

  @override
  void selectSubcategory(CalculationSubcategory subcategory) {
    debugPrint('CalculationsCategoriesWM: выбрана подкатегория: ${subcategory.name}');
    
    // Навигация к экрану расчетов
    context.router.push(CalculationRoute(subcategory: subcategory));
  }

  @override
  void openMeasurementSettings() {
    debugPrint('CalculationsCategoriesWM: открываем настройки единиц измерения');
    
    // Навигация к настройкам единиц измерения
    context.router.push(MeasurementSettingsRoute());
  }

  @override
  void dispose() {
    expandedCategories.dispose();
    super.dispose();
  }
}
