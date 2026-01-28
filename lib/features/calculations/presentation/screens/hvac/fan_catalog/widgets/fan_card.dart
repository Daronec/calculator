import 'package:auto_route/auto_route.dart';
import 'package:calc/core/hvac/equipment/fan_selection_request.dart';
import 'package:calc/core/hvac/equipment/fan_selection_result.dart';
import 'package:calc/core/hvac/equipment/working_point_data.dart';
import 'package:calc/core/hvac/system_curve_calculator.dart';
import 'package:calc/core/hvac/working_point_solver.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/fan_catalog/widgets/fan_badge.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/fan_catalog/widgets/fan_summary_row.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template fan_card.class}
/// Карточка вентилятора в каталоге.
/// 
/// Отображает информацию о вентиляторе и результатах подбора.
/// {@endtemplate}
class FanCard extends StatelessWidget {
  /// Результат подбора вентилятора
  final FanSelectionResult result;

  /// Требования для подбора (нужны для графика)
  final FanSelectionRequest request;

  /// {@macro fan_card.class}
  const FanCard(
    this.result, {
    super.key,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    final fan = result.fan;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${fan.manufacturer} ${fan.model}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            FanSummaryRow(
              label: l10n.workingPressure,
              value: l10n.pressureValue(result.workingPressure.toStringAsFixed(0)),
            ),
            FanSummaryRow(
              label: l10n.power,
              value: l10n.powerValue(result.power.toStringAsFixed(2)),
            ),
            const SizedBox(height: 8),
            FanBadge(fits: result.fits),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    // Строим кривую системы из требований
                    final systemCurve = SystemCurveCalculator.fromPoint(
                      flow: request.requiredFlow,
                      pressure: request.requiredPressure,
                    );

                    // Находим рабочую точку
                    final workingPoint = WorkingPointSolver.solve(
                      fanCurve: result.fan.pressureCurve,
                      systemCurve: systemCurve,
                    );

                    // Создаём данные для графика
                    final chartData = WorkingPointData(
                      fan: result.fan,
                      systemCurve: systemCurve,
                      workingPoint: workingPoint,
                    );

                    context.router.push(
                      WorkingPointRoute(data: chartData),
                    );
                  },
                  child: Text(l10n.chart),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: result.fits
                      ? () {
                          _selectFan(context, result);
                        }
                      : null,
                  child: Text(l10n.select),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Выбрать вентилятор для проекта
  void _selectFan(BuildContext context, FanSelectionResult result) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    // Показываем диалог подтверждения
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.selectFan),
        content: Text(
          l10n.selectFanMessage(
            result.fan.manufacturer,
            result.fan.model,
            result.workingPressure.toStringAsFixed(0),
            result.power.toStringAsFixed(2),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _confirmSelection(context, result);
            },
            child: Text(l10n.select),
          ),
        ],
      ),
    );
  }

  /// Подтвердить выбор вентилятора
  void _confirmSelection(BuildContext context, FanSelectionResult result) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    // Здесь можно добавить сохранение выбранного вентилятора
    // Например, через Provider, Riverpod, или локальное хранилище
    
    // Показываем уведомление об успешном выборе
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.fanSelected(
            result.fan.manufacturer,
            result.fan.model,
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    // Можно вернуться назад или остаться на экране
    // Navigator.of(context).pop(result);
  }
}

