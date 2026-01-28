import 'package:calc/features/calculations/domain/entities/calculation_subcategory.dart';
import 'package:calc/features/calculations/presentation/screens/calculations_categories/calculations_categories_wm.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template subcategory_tile.class}
/// SubcategoryTile - элемент подкатегории расчетов.
/// {@endtemplate}
class SubcategoryTile extends StatelessWidget {
  /// Подкатегория расчетов
  final CalculationSubcategory subcategory;

  /// WidgetModel для управления состоянием
  final ICalculationsCategoriesWM wm;

  /// {@macro subcategory_tile.class}
  const SubcategoryTile({
    super.key,
    required this.subcategory,
    required this.wm,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      return const SizedBox.shrink();
    }

    return ListTile(
      tileColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 4),
      leading: Text(subcategory.emoji, style: const TextStyle(fontSize: 20)),
      title: Text(
        subcategory.getLocalizedName(l10n),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.black54,
      ),
      onTap: () => wm.selectSubcategory(subcategory),
    );
  }
}
