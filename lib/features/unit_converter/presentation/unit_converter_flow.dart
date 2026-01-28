import 'package:auto_route/auto_route.dart';
import 'package:calc/features/unit_converter/di/unit_converter_scope.dart';
import 'package:calc/features/unit_converter/presentation/screens/unit_converter/unit_converter_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template unit_converter_flow.class}
/// Точка входа в фичу Конвертер единиц.
/// {@endtemplate}
@RoutePage(name: 'UnitConverterFlowRoute')
class UnitConverterFlow extends StatelessWidget implements AutoRouteWrapper {
  /// {@macro unit_converter_flow.class}
  const UnitConverterFlow({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return Provider<IUnitConverterScope>(
      create: (context) => UnitConverterScope(),
      dispose: (ctx, scope) => scope.dispose(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return UnitConverterScreen();
  }
}
