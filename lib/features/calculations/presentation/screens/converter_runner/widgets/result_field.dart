import 'package:calc/core/units/unit.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template result_field.class}
/// Поле результата конвертации (readonly).
/// 
/// Отображает результат в крупном шрифте с единицей измерения.
/// {@endtemplate}
class ResultField extends StatelessWidget {
  /// Значение результата
  final double value;

  /// Единица измерения результата
  final Unit unit;

  /// {@macro result_field.class}
  const ResultField({
    super.key,
    required this.value,
    required this.unit,
  });

  /// Форматировать число для отображения
  /// 
  /// Убирает лишние нули после запятой.
  String _formatNumber(double number) {
    if (number == number.roundToDouble()) {
      return number.toInt().toString();
    }
    return number.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.result ?? 'Результат',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '${_formatNumber(value)} ${unit.symbol}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
