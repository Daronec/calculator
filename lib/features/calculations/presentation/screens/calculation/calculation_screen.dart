import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/features/calculations/domain/entities/calculation_subcategory.dart';
import 'package:calc/features/calculations/presentation/screens/calculator_runner/calculator_runner_screen.dart';
import 'package:calc/features/calculations/presentation/screens/converter_runner/converter_runner_screen.dart';
import 'package:calc/uikit/buttons/app_icon_button.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import 'calculation_wm.dart';

/// {@template calculation_screen.class}
/// CalculationScreen - экран конкретного расчета.
/// {@endtemplate}
@RoutePage()
class CalculationScreen extends BaseWidget<ICalculationWM> {
  /// Подкатегория расчета
  final CalculationSubcategory subcategory;

  /// {@macro calculation_screen.class}
  const CalculationScreen({
    super.key,
    required this.subcategory,
    WidgetModelFactory wmFactory = defaultCalculationWMFactory,
  }) : super(wmFactory);

  @override
  Widget buildDesktop(ICalculationWM wm) {
    // Проверяем, является ли это конвертером
    final converterConfig = subcategory.converterConfig;
    if (converterConfig != null) {
      return ConverterRunnerScreen(config: converterConfig);
    }

    // Проверяем, является ли это калькулятором
    final calculator = subcategory.calculator;
    if (calculator != null) {
      return CalculatorRunnerScreen(calculator: calculator);
    }

    // Если ничего не найдено, показываем заглушку (аналогично mobile)
    return buildMobile(wm);
  }

  @override
  Widget buildMobile(ICalculationWM wm) {
    final l10n = wm.l10n;

    // Проверяем, является ли это конвертером
    final converterConfig = subcategory.converterConfig;
    if (converterConfig != null) {
      return ConverterRunnerScreen(config: converterConfig);
    }

    // Проверяем, является ли это калькулятором
    final calculator = subcategory.calculator;
    if (calculator != null) {
      return CalculatorRunnerScreen(calculator: calculator);
    }

    // Если калькулятор не найден, показываем заглушку
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(
            subcategory.getLocalizedName(l10n),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.deepPurple[800],
          elevation: 0,
          leading: AppIconButton(
            onPressed: wm.goBack,
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Заглушка
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        subcategory.emoji,
                        style: const TextStyle(fontSize: 80),
                      ),
                      const Height(20),
                      Text(
                        subcategory.getLocalizedName(l10n),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Height(20),
                      Text(
                        l10n.calculationScreenInDevelopment,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Height(40),
                      ElevatedButton(
                        onPressed: wm.goBack,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                        child: Text(l10n.back),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
