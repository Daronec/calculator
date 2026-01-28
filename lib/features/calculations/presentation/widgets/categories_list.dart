import 'package:calc/features/calculations/domain/entities/calculation_category.dart';
import 'package:calc/features/calculations/presentation/screens/calculations_categories/calculations_categories_wm.dart';
import 'package:calc/features/calculations/presentation/widgets/expandable_category_card.dart';
import 'package:flutter/material.dart';

/// {@template categories_list.class}
/// CategoriesList - список категорий расчетов.
/// {@endtemplate}
class CategoriesList extends StatelessWidget {
  /// WidgetModel для управления состоянием
  final ICalculationsCategoriesWM wm;

  /// {@macro categories_list.class}
  const CategoriesList({
    super.key,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<CalculationCategory>>(
      valueListenable: wm.expandedCategories,
      builder: (context, expandedCategories, child) {
        return Column(
          children: CalculationCategory.values.map((category) {
            return ExpandableCategoryCard(
              category: category,
              wm: wm,
              expandedCategories: expandedCategories,
            );
          }).toList(),
        );
      },
    );
  }
}
