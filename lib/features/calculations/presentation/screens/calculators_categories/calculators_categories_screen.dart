import 'package:auto_route/auto_route.dart';
import 'package:calc/core/calculators/calculator_category.dart';
import 'package:calc/core/calculators/calculator_registry.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template calculators_categories_screen.class}
/// Экран списка калькуляторов по категории.
/// 
/// Декларативный экран - работает только с CalculatorRegistry.
/// Не знает про конкретные калькуляторы.
/// {@endtemplate}
@RoutePage()
class CalculatorsCategoriesScreen extends StatelessWidget {
  /// Категория калькуляторов
  final CalculatorCategory category;

  /// {@macro calculators_categories_screen.class}
  const CalculatorsCategoriesScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    final calculators = CalculatorRegistry.byCategory(category);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getCategoryName(category, l10n)),
      ),
      body: calculators.isEmpty
          ? Center(
              child: Text(l10n.calculatorsNotFound),
            )
          : ListView.builder(
              itemCount: calculators.length,
              itemBuilder: (context, index) {
                final descriptor = calculators[index];
                return ListTile(
                  title: Text(descriptor.title),
                  onTap: () => context.router.push(
                    CalculatorRunnerRoute(
                      calculator: descriptor.calculator,
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _getCategoryName(CalculatorCategory category, AppLocalizations l10n) {
    switch (category) {
      case CalculatorCategory.construction:
        return l10n.constructionCategory;
      case CalculatorCategory.hvac:
        return l10n.hvacCategory;
      case CalculatorCategory.electrical:
        return l10n.electricalCategory;
      case CalculatorCategory.converters:
        return l10n.convertersCategory;
    }
  }
}

