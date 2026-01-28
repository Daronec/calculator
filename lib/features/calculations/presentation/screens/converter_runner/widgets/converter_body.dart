import 'package:calc/core/units/units_registry.dart';
import 'package:calc/features/calculations/domain/converters/converter_config.dart';
import 'package:calc/features/calculations/presentation/screens/converter_runner/converter_wm.dart';
import 'package:calc/features/calculations/presentation/screens/converter_runner/widgets/result_field.dart';
import 'package:calc/features/calculations/presentation/screens/converter_runner/widgets/unit_row.dart';
import 'package:calc/features/calculations/presentation/screens/converter_runner/widgets/value_input.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template converter_body.class}
/// Тело экрана конвертера.
/// 
/// Отображает:
/// - поле ввода значения
/// - строку с единицами и кнопкой swap
/// - поле результата (readonly)
/// {@endtemplate}
class ConverterBody extends StatelessWidget {
  /// Конфигурация конвертера
  final ConverterConfig config;

  /// {@macro converter_body.class}
  const ConverterBody({
    super.key,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final wm = context.watch<ConverterWM>();
    final availableUnits = UnitsRegistry.forQuantity(config.quantity);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Поле ввода значения
          ValueInput(
            value: wm.value,
            unit: wm.from,
            onChanged: wm.setValue,
          ),
          const SizedBox(height: 16),
          // Строка с единицами и кнопкой swap
          UnitRow(
            from: wm.from,
            to: wm.to,
            availableUnits: availableUnits,
            onFromChanged: wm.setFrom,
            onToChanged: wm.setTo,
            onSwap: wm.swapUnits,
          ),
          const SizedBox(height: 16),
          // Поле результата (readonly)
          ResultField(
            value: wm.result,
            unit: wm.to,
          ),
        ],
      ),
    );
  }
}
