import 'package:calc/features/calculations/domain/entities/calculation_category.dart';
import 'package:calc/features/calculations/domain/entities/calculation_subcategory.dart';
import 'package:calc/features/calculations/presentation/screens/calculations_categories/calculations_categories_wm.dart';
import 'package:calc/features/calculations/presentation/widgets/subcategory_tile.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/others/app_divider.dart';
import 'package:flutter/material.dart';

/// {@template expandable_category_card.class}
/// ExpandableCategoryCard - раскрывающаяся карточка категории расчетов.
/// {@endtemplate}
class ExpandableCategoryCard extends StatelessWidget {
  /// Категория расчетов
  final CalculationCategory category;

  /// WidgetModel для управления состоянием
  final ICalculationsCategoriesWM wm;

  /// Множество раскрытых категорий
  final Set<CalculationCategory> expandedCategories;

  /// {@macro expandable_category_card.class}
  const ExpandableCategoryCard({
    super.key,
    required this.category,
    required this.wm,
    required this.expandedCategories,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      return const SizedBox.shrink();
    }

    final isExpanded = expandedCategories.contains(category);
    final subcategories = CalculationSubcategory.getSubcategoriesForCategory(
      category,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 1, color: Colors.grey),
        ),
        child: Column(
          children: [
            // Заголовок категории
            ListTile(
              tileColor: Colors.transparent,
              contentPadding: const EdgeInsets.all(8),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    category.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              title: Text(
                category.getLocalizedName(l10n),
                style: const TextStyle(
                  fontSize: 16,
                  height: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),

              trailing: Icon(
                isExpanded ? Icons.expand_less : Icons.expand_more,
                color: Colors.black54,
              ),
              onTap: () => wm.toggleCategory(category),
            ),
            // Подкатегории
            if (isExpanded) ...[
              const AppDivider(height: 1),
              ...subcategories.map((subcategory) {
                return SubcategoryTile(subcategory: subcategory, wm: wm);
              }),
            ],
          ],
        ),
      ),
    );
  }
}
