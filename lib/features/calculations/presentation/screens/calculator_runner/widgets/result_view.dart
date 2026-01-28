import 'package:calc/core/calculators/result.dart';
import 'package:flutter/material.dart';

/// {@template result_view.class}
/// Виджет отображения результата расчета.
/// 
/// Отображает метку и значение с единицей измерения.
/// {@endtemplate}
class ResultView extends StatelessWidget {
  /// Результат расчета
  final CalculationResult result;

  /// {@macro result_view.class}
  const ResultView(
    this.result, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        title: Text(
          result.label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          '${result.value.value.toStringAsFixed(2)} ${result.value.unit.symbol}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}

