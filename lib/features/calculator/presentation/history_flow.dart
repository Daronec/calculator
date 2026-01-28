import 'package:auto_route/auto_route.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:calc/features/calculator/presentation/screens/history/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template history_flow.class}
/// Точка входа в фичу История.
/// {@endtemplate}
@RoutePage(name: 'HistoryFlowRoute')
class HistoryFlow extends StatelessWidget implements AutoRouteWrapper {
  /// {@macro history_flow.class}
  const HistoryFlow({super.key});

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
    return HistoryScreen();
  }
}
