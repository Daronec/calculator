import 'package:flutter/material.dart';

/// {@template fan_summary_row.class}
/// Строка с параметром вентилятора.
/// 
/// Компактное отображение метки и значения.
/// {@endtemplate}
class FanSummaryRow extends StatelessWidget {
  /// Метка параметра
  final String label;

  /// Значение параметра
  final String value;

  /// {@macro fan_summary_row.class}
  const FanSummaryRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

