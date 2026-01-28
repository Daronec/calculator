import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/features/calculations/presentation/widgets/categories_list.dart';
import 'package:calc/uikit/buttons/app_icon_button.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import 'calculations_categories_wm.dart';

/// {@template calculations_categories_screen.class}
/// CalculationsCategoriesScreen - экран категорий расчетов.
/// {@endtemplate}
@RoutePage()
class CalculationsCategoriesScreen
    extends BaseWidget<ICalculationsCategoriesWM> {
  /// {@macro calculations_categories_screen.class}
  const CalculationsCategoriesScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultCalculationsCategoriesWMFactory,
  }) : super(wmFactory);

  @override
  Widget buildDesktop(ICalculationsCategoriesWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(ICalculationsCategoriesWM wm) {
    final l10n = wm.l10n;
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(
            l10n.calculationsTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.deepPurple[800],
          elevation: 0,
          automaticallyImplyLeading: false,
          actions: [
            // Кнопка настроек единиц измерения
            AppIconButton(
              onPressed: wm.openMeasurementSettings,
              child: const Icon(Icons.straighten, color: Colors.white),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(children: [CategoriesList(wm: wm)]),
        ),
      ),
    );
  }
}
