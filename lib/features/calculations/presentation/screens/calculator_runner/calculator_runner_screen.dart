import 'package:auto_route/auto_route.dart';
import 'package:calc/core/calculators/calculator.dart';
import 'package:calc/features/calculations/presentation/screens/calculator_runner/calculator_runner_wm.dart';
import 'package:calc/features/calculations/presentation/screens/calculator_runner/widgets/field_input.dart';
import 'package:calc/features/calculations/presentation/screens/calculator_runner/widgets/result_view.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template calculator_runner_screen.class}
/// Универсальный экран для запуска любого калькулятора.
/// 
/// Не знает ни одного конкретного калькулятора.
/// Работает с любыми Calculator через schema.
/// Заменяет 36+ экранов и WM.
/// {@endtemplate}
@RoutePage()
class CalculatorRunnerScreen extends StatelessWidget {
  /// Калькулятор для запуска
  final Calculator calculator;

  /// {@macro calculator_runner_screen.class}
  const CalculatorRunnerScreen({
    super.key,
    required this.calculator,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(calculator.schema.title),
      ),
      body: ChangeNotifierProvider(
        create: (_) {
          final wm = CalculatorRunnerWM(calculator: calculator);
          final l10n = AppLocalizations.of(context);
          if (l10n != null) {
            wm.setLocalization(l10n);
          }
          return wm;
        },
        child: const _CalculatorRunnerBody(),
      ),
    );
  }
}

/// Тело экрана калькулятора
class _CalculatorRunnerBody extends StatelessWidget {
  const _CalculatorRunnerBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    final wm = context.watch<CalculatorRunnerWM>();
    final schema = wm.calculator.schema;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Поля ввода
        ...schema.fields.map(
          (field) => FieldInput(field: field),
        ),
        const SizedBox(height: 16),
        // Кнопка расчета
        ElevatedButton(
          onPressed: wm.canCalculate ? wm.calculate : null,
          child: Text(l10n.calculate),
        ),
        const SizedBox(height: 24),
        // Результаты
        if (wm.results.isNotEmpty) ...[
          Text(
            l10n.results,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ...wm.results.map((result) => ResultView(result)),
        ],
      ],
    );
  }
}

