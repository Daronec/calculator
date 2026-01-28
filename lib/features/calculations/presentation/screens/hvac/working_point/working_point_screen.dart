import 'package:auto_route/auto_route.dart';
import 'package:calc/core/hvac/equipment/working_point_data.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/working_point/widgets/working_point_chart.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template working_point_screen.class}
/// Экран графика рабочей точки вентилятора.
/// 
/// Отображает характеристическую кривую и рабочую точку.
/// {@endtemplate}
@RoutePage()
class WorkingPointScreen extends StatelessWidget {
  /// Данные для графика
  final WorkingPointData data;

  /// {@macro working_point_screen.class}
  const WorkingPointScreen({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${data.fan.manufacturer} ${data.fan.model}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            WorkingPointChart(data: data),
            const SizedBox(height: 24),
            _buildInfo(context),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.parameters,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (data.workingPoint != null) ...[
              Text(
                l10n.workingPoint,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                l10n.airFlowValue(data.workingPoint!.flow.toStringAsFixed(2)),
              ),
              Text(
                l10n.pressureValue(data.workingPoint!.pressure.toStringAsFixed(0)),
              ),
            ],
            if (data.systemCurve != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.systemCurve,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(l10n.systemCurveCoefficient(data.systemCurve!.k.toStringAsFixed(2))),
            ],
          ],
        ),
      ),
    );
  }
}

