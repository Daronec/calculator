import 'package:auto_route/auto_route.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/features/calculations/domain/entities/calculation_subcategory.dart';
import 'package:calc/features/calculations/presentation/screens/calculation/calculation_model.dart';
import 'package:calc/features/calculations/presentation/screens/calculation/calculation_screen.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

/// DI factory for [CalculationWM].
CalculationWM defaultCalculationWMFactory(BuildContext context) {
  final snackController = SnackQueueProvider.of(context);
  // Получаем subcategory из аргументов роута
  final route = context.routeData;
  final args = route.args as CalculationRouteArgs?;
  final subcategory = args?.subcategory ?? CalculationSubcategory.electricalCalculations;
  
  return CalculationWM(
    CalculationModel(),
    snackController: snackController,
    subcategory: subcategory,
  );
}

/// Interface for [CalculationWM].
abstract interface class ICalculationWM implements IBaseWidgetModel {
  /// Подкатегория расчета
  CalculationSubcategory get subcategory;

  /// Вернуться назад
  void goBack();
}

/// {@template calculation_wm.class}
/// [WidgetModel] for [CalculationScreen].
/// {@endtemplate}
final class CalculationWM extends BaseWidgetModel<CalculationScreen, CalculationModel> implements ICalculationWM {

  /// Подкатегория расчета
  final CalculationSubcategory _subcategory;

  @override
  CalculationSubcategory get subcategory => _subcategory;

  @override
  void goBack() {
    debugPrint('CalculationWM: возвращаемся назад');
    Navigator.of(context).pop();
  }

  /// {@macro calculation_wm.class}
  CalculationWM(
    super._model, {
    required super.snackController,
    required CalculationSubcategory subcategory,
  }) : _subcategory = subcategory;
}
