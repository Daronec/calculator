import 'package:auto_route/auto_route.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template calculator_flow.class}
/// Точка входа в фичу Калькулятор.
/// {@endtemplate}
@RoutePage(name: 'CalculatorFlowRoute')
class CalculatorFlow extends StatelessWidget implements AutoRouteWrapper {
  /// {@macro calculator_flow.class}
  const CalculatorFlow({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return Provider<ICalculatorScope>(
      create: (context) => CalculatorScope.create(context),
      dispose: (ctx, scope) => scope.dispose(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CalculatorScreen();
  }
}
