import 'package:auto_route/auto_route.dart';
import 'package:calc/features/app/presentation/screens/measurement_settings/measurement_settings_screen.dart';
import 'package:calc/features/app/presentation/screens/measurement_settings/measurement_settings_wm.dart';
import 'package:calc/features/app/presentation/screens/settings/settings_screen.dart';
import 'package:calc/features/app/presentation/screens/settings/settings_wm.dart';
import 'package:calc/features/calculations/domain/entities/calculation_subcategory.dart';
import 'package:calc/features/calculations/presentation/screens/calculation/calculation_screen.dart';
import 'package:calc/features/calculations/presentation/screens/calculation/calculation_wm.dart';
import 'package:calc/features/calculations/presentation/screens/calculations_categories/calculations_categories_screen.dart';
import 'package:calc/features/calculations/presentation/screens/calculations_categories/calculations_categories_wm.dart';
import 'package:calc/core/calculators/calculator.dart';
import 'package:calc/core/calculators/calculator_category.dart';
import 'package:calc/core/hvac/equipment/fan_selection_request.dart';
import 'package:calc/core/hvac/equipment/fan_selection_result.dart';
import 'package:calc/core/hvac/equipment/working_point_data.dart';
import 'package:calc/features/calculations/presentation/screens/calculator_runner/calculator_runner_screen.dart';
import 'package:calc/features/calculations/presentation/screens/calculators_categories/calculators_categories_screen.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/fan_catalog/fan_catalog_screen.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/working_point/working_point_screen.dart';
// Старые калькуляторы удалены - теперь используются через core/calculators и CalculatorRunnerScreen
import 'package:calc/features/calculator/presentation/calculator_flow.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_screen.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_wm.dart';
import 'package:calc/features/calculator/presentation/screens/history/history_screen.dart';
import 'package:calc/features/calculator/presentation/screens/history/history_wm.dart';
import 'package:calc/features/calculator/presentation/screens/paperless_tape/paperless_tape_screen.dart';
import 'package:calc/features/calculator/presentation/screens/paperless_tape/paperless_tape_wm.dart';
import 'package:calc/features/notebook/presentation/notebook_flow.dart';
import 'package:calc/features/notebook/presentation/screens/notebook/notebook_wm.dart';
import 'package:calc/features/calculations/presentation/calculations_flow.dart';
import 'package:calc/features/app/presentation/main_flow.dart';
import 'package:calc/features/unit_converter/presentation/screens/unit_converter/unit_converter_screen.dart';
import 'package:calc/features/unit_converter/presentation/screens/unit_converter/unit_converter_wm.dart';
import 'package:calc/features/unit_converter/presentation/unit_converter_flow.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import '../calculator/presentation/history_flow.dart';
import '../calculator/presentation/paperless_tape_flow.dart';
import '../notebook/domain/entities/note_input_source.dart';
import '../notebook/domain/entities/note_type.dart';
import '../notebook/presentation/screens/notebook/notebook_screen.dart';
import '../notebook/presentation/screens/note_editor/note_editor_screen.dart';

part 'app_router.gr.dart';

/// {@template router.class}
/// Main point of the application navigation.
/// {@endtemplate}
@AutoRouterConfig(replaceInRouteName: 'Flow|Screen|Widget,Route')
abstract class AppRouter extends _$AppRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material();

  /// {@macro router.class}
  AppRouter({super.navigatorKey});
}
