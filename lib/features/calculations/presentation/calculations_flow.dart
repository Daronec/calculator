import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/// {@template calculations_flow.class}
/// Точка входа в фичу Расчёты.
/// {@endtemplate}
@RoutePage(name: 'CalculationsFlowRoute')
class CalculationsFlow extends StatelessWidget implements AutoRouteWrapper {
  /// {@macro calculations_flow.class}
  const CalculationsFlow({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return this;
  }

  @override
  Widget build(BuildContext context) {
    return const AutoRouter();
  }
}
