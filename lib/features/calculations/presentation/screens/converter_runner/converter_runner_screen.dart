import 'package:calc/features/calculations/domain/converters/converter_config.dart';
import 'package:calc/features/calculations/presentation/screens/converter_runner/converter_wm.dart';
import 'package:calc/features/calculations/presentation/screens/converter_runner/widgets/converter_body.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template converter_runner_screen.class}
/// Универсальный экран для конвертации единиц измерения.
/// 
/// Отдельный Runner для конвертеров:
/// - не использует CalculatorRunner
/// - работает только с одним числом (не выражения)
/// - корректно обрабатывает offset units (°C ↔ °F ↔ K)
/// - масштабируется на десятки конвертеров
/// 
/// Никаких операторов, выражений, памяти.
/// {@endtemplate}
class ConverterRunnerScreen extends StatelessWidget {
  /// Конфигурация конвертера
  final ConverterConfig config;

  /// {@macro converter_runner_screen.class}
  const ConverterRunnerScreen({
    super.key,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }

    // Получаем локализованное название
    final title = _getLocalizedTitle(l10n);

    return ChangeNotifierProvider(
      create: (_) => ConverterWM(
        from: config.defaultFrom,
        to: config.defaultTo,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
        ),
        body: ConverterBody(
          config: config,
        ),
      ),
    );
  }

  /// Получить локализованное название конвертера
  String _getLocalizedTitle(AppLocalizations l10n) {
    // Маппинг ID конвертера на ключи локализации
    switch (config.id) {
      case 'volume':
        return l10n.converterVolumeTitle;
      case 'temperature':
        return l10n.converterTemperatureTitle;
      case 'pressure':
        return l10n.converterPressureTitle;
      case 'length':
        return l10n.converterLengthTitle;
      case 'weight':
        return l10n.converterWeightTitle;
      case 'flowRate':
        return l10n.converterFlowRateTitle;
      case 'density':
        return l10n.converterDensityTitle;
      case 'torque':
        return l10n.converterTorqueTitle;
      case 'moment':
        return l10n.converterMomentTitle;
      case 'mechanicalPower':
        return l10n.converterMechanicalPowerTitle;
      case 'electricalCurrent':
        return l10n.converterElectricalCurrentTitle;
      case 'electricalVoltage':
        return l10n.converterElectricalVoltageTitle;
      case 'electricalPower':
        return l10n.converterElectricalPowerTitle;
      case 'weightOfLiquids':
        return l10n.converterWeightOfLiquidsTitle;
      case 'fluid':
        return l10n.converterFluidTitle;
      default:
        return config.titleKey;
    }
  }
}
