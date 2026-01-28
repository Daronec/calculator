import 'package:calc/core/units/unit.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template unit_row.class}
/// Строка с единицами измерения и кнопкой swap.
/// 
/// Отображает:
/// - Dropdown для единицы "от"
/// - Кнопку swap (⇄)
/// - Dropdown для единицы "к"
/// {@endtemplate}
class UnitRow extends StatelessWidget {
  /// Единица "от"
  final Unit from;

  /// Единица "к"
  final Unit to;

  /// Доступные единицы измерения
  final List<Unit> availableUnits;

  /// Callback при изменении единицы "от"
  final ValueChanged<Unit> onFromChanged;

  /// Callback при изменении единицы "к"
  final ValueChanged<Unit> onToChanged;

  /// Callback при нажатии на кнопку swap
  final VoidCallback onSwap;

  /// {@macro unit_row.class}
  const UnitRow({
    super.key,
    required this.from,
    required this.to,
    required this.availableUnits,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onSwap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        // Dropdown для единицы "от"
        Expanded(
          child: DropdownButton<Unit>(
            value: from,
            isExpanded: true,
            items: availableUnits
                .map(
                  (unit) => DropdownMenuItem<Unit>(
                    value: unit,
                    child: Text(unit.symbol),
                  ),
                )
                .toList(),
            onChanged: (newUnit) {
              if (newUnit != null) {
                onFromChanged(newUnit);
              }
            },
          ),
        ),
        const SizedBox(width: 8),
        // Кнопка swap
        IconButton(
          onPressed: onSwap,
          icon: const Icon(Icons.swap_horiz),
          tooltip: l10n?.swapUnitsTooltip ?? 'Поменять местами',
        ),
        const SizedBox(width: 8),
        // Dropdown для единицы "к"
        Expanded(
          child: DropdownButton<Unit>(
            value: to,
            isExpanded: true,
            items: availableUnits
                .map(
                  (unit) => DropdownMenuItem<Unit>(
                    value: unit,
                    child: Text(unit.symbol),
                  ),
                )
                .toList(),
            onChanged: (newUnit) {
              if (newUnit != null) {
                onToChanged(newUnit);
              }
            },
          ),
        ),
      ],
    );
  }
}
