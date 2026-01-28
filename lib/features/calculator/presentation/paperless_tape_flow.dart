import 'package:auto_route/auto_route.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:calc/features/calculator/presentation/screens/paperless_tape/paperless_tape_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template paperless_tape_flow.class}
/// Точка входа в фичу Paperless Tape.
/// {@endtemplate}
@RoutePage(name: 'PaperlessTapeFlowRoute')
class PaperlessTapeFlow extends StatelessWidget implements AutoRouteWrapper {
  /// {@macro paperless_tape_flow.class}
  const PaperlessTapeFlow({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    // Пытаемся получить существующий scope из родительского контекста
    // Если scope уже существует (например, в CalculatorFlow), используем его
    // Иначе создаем новый
    ICalculatorScope? existingScope;
    try {
      existingScope = Provider.of<ICalculatorScope>(context, listen: false);
    } catch (e) {
      // Scope не найден, будет создан новый
      existingScope = null;
    }
    
    if (existingScope != null) {
      // Если scope уже существует, используем его
      print('PaperlessTapeFlow: используем существующий CalculatorScope');
      return Provider<ICalculatorScope>.value(
        value: existingScope,
        child: this,
      );
    } else {
      // Если scope не найден, создаем новый
      print('PaperlessTapeFlow: создаем новый CalculatorScope');
      return Provider<ICalculatorScope>(
        create: (context) => CalculatorScope.create(context),
        dispose: (ctx, scope) => scope.dispose(),
        child: this,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaperlessTapeScreen();
  }
}
