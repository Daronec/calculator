import 'package:calc/features/calculator/presentation/screens/calculator/calculator_wm.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/widgets/calculator_display_widget_v2.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:calc/uikit/progress/app_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'keyboard_calculator.dart';

/// {@template calculator_landscape_layout.class}
/// CalculatorLandscapeLayout - лейаут калькулятора для ландшафтной ориентации.
/// {@endtemplate}
class CalculatorLandscapeLayout extends StatelessWidget {
  /// {@macro calculator_landscape_layout.class}
  const CalculatorLandscapeLayout({
    super.key,
    required this.wm,
  });

  /// WidgetModel калькулятора
  final ICalculatorWM wm;

  @override
  Widget build(BuildContext context) {
    final displayController = context.read<ICalculatorScope>().displayController;
    
    return Row(
      children: [
        // Левая часть - дисплей и контекст
        Expanded(
          flex: 2,
          child: Column(
            children: [
              // Дисплей калькулятора
              ValueListenableBuilder<bool>(
                valueListenable: wm.isConversionMode,
                builder: (context, isConversionMode, child) {
                  return ValueListenableBuilder<String>(
                    valueListenable: wm.memoryIndicator,
                    builder: (context, memoryIndicator, child) {
                      return ValueListenableBuilder<String>(
                        valueListenable: wm.rightUnitDisplay,
                        builder: (context, rightUnit, child) {
                          return ValueListenableBuilder<String>(
                            valueListenable: wm.leftUnitDisplay,
                            builder: (context, leftUnit, child) {
                              final additionalPadding = wm.calculateLeftUnitPadding();
                              return ValueListenableBuilder<String>(
                                valueListenable: wm.currentUnit,
                                builder: (context, currentUnit, child) {
                                  return CalculatorDisplayWidget(
                                    display: displayController!,
                                    wm: wm,
                                    memoryIndicator: memoryIndicator,
                                    isConversionMode: isConversionMode,
                                    leftUnit: leftUnit,
                                    rightUnit: rightUnit,
                                    additionalPadding: additionalPadding,
                                    currentUnit: currentUnit,
                                    pipeMaterial: wm.pipeMaterial,
                                    pipeNominalInch: wm.pipeNominalInch,
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
              // Контекстная информация (трубы, фитинги и т.д.)
              Expanded(
                child: _buildContextArea(context),
              ),
            ],
          ),
        ),
        // Правая часть - клавиатура
        Expanded(
          flex: 3,
          child: KeyboardCalculator(wm: wm),
        ),
      ],
    );
  }

  /// Построение области контекста
  Widget _buildContextArea(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: wm.isCalculating,
      builder: (context, isCalculating, _) {
        if (isCalculating) {
          return const Center(
            child: AppProgressBar(
              maximum: 100,
              progress: 50,
            ),
          );
        }

        return ValueListenableBuilder<String>(
          valueListenable: wm.detailedDisplay,
          builder: (context, detailedDisplay, _) {
            if (detailedDisplay.isEmpty) {
              return const SizedBox.shrink();
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Детальное отображение
                  if (detailedDisplay.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        detailedDisplay,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
