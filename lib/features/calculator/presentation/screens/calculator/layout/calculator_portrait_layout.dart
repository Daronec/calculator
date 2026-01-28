import 'package:calc/features/calculator/presentation/screens/calculator/calculator_wm.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/widgets/calculator_display_widget_v2.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_display_controller.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'keyboard_calculator.dart';

/// {@template calculator_portrait_layout.class}
/// CalculatorPortraitLayout - лейаут калькулятора для портретной ориентации.
/// {@endtemplate}
class CalculatorPortraitLayout extends StatefulWidget {
  /// WidgetModel для управления состоянием
  final ICalculatorWM wm;

  /// {@macro calculator_portrait_layout.class}
  const CalculatorPortraitLayout({super.key, required this.wm});

  @override
  State<CalculatorPortraitLayout> createState() =>
      _CalculatorPortraitLayoutState();
}

class _CalculatorPortraitLayoutState extends State<CalculatorPortraitLayout> {
  late final CalculatorDisplayController _displayController;

  @override
  void initState() {
    super.initState();
    
    // Создаём DisplayController в UI-слое
    _displayController = CalculatorDisplayController();
    
    // Подключаем его к scope для обновления через DisplayService
    // Используем addPostFrameCallback, так как context доступен только после первого build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      final scope = context.read<ICalculatorScope>();
      scope.setDisplayController(_displayController);
      debugPrint('DisplayController подключён к scope');
    });
  }

  @override
  void dispose() {
    _displayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: widget.wm.isConversionMode,
          builder: (context, isConversionMode, child) {
            return ValueListenableBuilder<String>(
              valueListenable: widget.wm.memoryIndicator,
              builder: (context, memoryIndicator, child) {
                return ValueListenableBuilder<String>(
                  valueListenable: widget.wm.rightUnitDisplay,
                  builder: (context, rightUnit, child) {
                    return ValueListenableBuilder<String>(
                      valueListenable: widget.wm.leftUnitDisplay,
                      builder: (context, leftUnit, child) {
                        final additionalPadding =
                            widget.wm.calculateLeftUnitPadding();
                        return ValueListenableBuilder<String>(
                          valueListenable: widget.wm.currentUnit,
                          builder: (context, currentUnit, child) {
                            // Используем новый виджет с DisplayController
                            return CalculatorDisplayWidget(
                              display: _displayController,
                              wm: widget.wm,
                              memoryIndicator: memoryIndicator,
                              isConversionMode: isConversionMode,
                              leftUnit: leftUnit,
                              rightUnit: rightUnit,
                              additionalPadding: additionalPadding,
                              currentUnit: currentUnit,
                              pipeMaterial: widget.wm.pipeMaterial,
                              pipeNominalInch: widget.wm.pipeNominalInch,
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
        // Клавиатура
        Expanded(child: KeyboardCalculator(wm: widget.wm)),
      ],
    );
  }
}
