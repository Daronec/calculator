import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/layout/calculator_landscape_layout.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/layout/calculator_portrait_layout.dart';
import 'package:calc/uikit/scaffold/default_app_bar.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import 'calculator_wm.dart';

/// {@template calculator_screen.class}
/// CalculatorScreen - главный экран калькулятора.
/// {@endtemplate}
@RoutePage()
class CalculatorScreen extends BaseWidget<ICalculatorWM> {
  /// {@macro calculator_screen.class}
  CalculatorScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultCalculatorWMFactory,
  }) : super(wmFactory) {
    debugPrint('HomeScreen: constructor called');
  }

  @override
  Widget buildDesktop(ICalculatorWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(ICalculatorWM wm) {
    return SafeArea(
      child: Builder(
        builder: (context) {
          // Получаем размеры экрана из MediaQuery
          final mediaQuery = MediaQuery.of(context);
          final screenSize = mediaQuery.size;
          
          // Обновляем ориентацию в WidgetModel
          wm.updateOrientation(screenSize);
          
          return Scaffold(
            backgroundColor: Colors.grey[100],
            appBar: DefaultAppBar(
              title: Text(
                wm.l10n.calculatorTitle,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              actions: [
                // Кнопка настроек единиц измерения
                IconButton(
                  icon: const Icon(Icons.straighten, color: Colors.white),
                  onPressed: wm.openMeasurementSettings,
                  tooltip: wm.l10n.measurementSettingsTooltip,
                ),
            // Переключатель режимов
            // ValueListenableBuilder<bool>(
            //   valueListenable: wm.isScientificMode,
            //   builder: (context, isScientific, child) {
            //     return IconButton(
            //       icon: Icon(
            //         isScientific ? Icons.calculate : Icons.functions,
            //         color: Colors.white,
            //       ),
            //       onPressed: wm.toggleMode,
            //       tooltip: isScientific ? wm.l10n.switchToSimpleModeTooltip : wm.l10n.switchToScientificModeTooltip,
            //     );
            //   },
            // ),
            IconButton(
              icon: const Icon(Icons.history, color: Colors.white),
              onPressed: wm.onHistoryPressed,
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: wm.onSettingsPressed,
            ),
          ],
            ),
            body: ValueListenableBuilder<bool>(
              valueListenable: wm.isLandscape,
              builder: (context, isLandscape, child) {
                // Дополнительно проверяем ориентацию через MediaQuery
                final mediaQuery = MediaQuery.of(context);
                final isActuallyLandscape = mediaQuery.size.width > mediaQuery.size.height;
                
                if (isActuallyLandscape) {
                  return CalculatorLandscapeLayout(wm: wm);
                } else {
                  return CalculatorPortraitLayout(wm: wm);
                }
              },
            ),
          );
        },
      ),
    );
  }


}